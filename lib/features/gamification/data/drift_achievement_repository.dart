import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/local_date.dart';
import '../../learn/domain/course.dart';
import '../domain/achievement.dart';
import '../domain/level.dart';
import '../domain/progress_repository.dart';
import 'drift_attendance_repository.dart';

class DriftAchievementRepository implements AchievementRepository {
  DriftAchievementRepository(this._db, this._clock);

  /// Quests offered each day, all of which make a full homework day.
  static const _questsPerDay = 3;

  /// The same rule as [Kana.kind], in SQL.
  static const _isBasic =
      'LENGTH(k.character) = 1 '
      "AND INSTR('${Kana.voicedCharacters}', k.character) = 0";

  final AppDatabase _db;
  final Clock _clock;

  late final _attendance = DriftAttendanceRepository(_db, _clock);

  Selectable<QueryRow> get _totals => _db.customSelect(
    '''
    SELECT
      (SELECT COUNT(*) FROM lesson_progress) AS lessons,
      (SELECT COUNT(*) FROM lesson_progress
        WHERE best_accuracy >= 1) AS perfect,
      (SELECT COUNT(*) FROM kana_characters k
        JOIN lesson_progress p ON p.lesson_id = k.lesson_id
        WHERE k.script = 'hiragana' AND $_isBasic) AS hiragana,
      (SELECT COUNT(*) FROM kana_characters k
        JOIN lesson_progress p ON p.lesson_id = k.lesson_id
        WHERE k.script = 'katakana' AND $_isBasic) AS katakana,
      (SELECT COUNT(*) FROM kana_characters k
        JOIN lesson_progress p ON p.lesson_id = k.lesson_id
        WHERE NOT ($_isBasic)) AS voiced,
      (SELECT COUNT(*) FROM vocabulary v
        JOIN lesson_progress p ON p.lesson_id = v.lesson_id) AS words,
      (SELECT COUNT(*) FROM grammar_points g
        JOIN lesson_progress p ON p.lesson_id = g.lesson_id) AS grammar,
      (SELECT COUNT(*) FROM dialogues d
        JOIN lesson_progress p ON p.lesson_id = d.lesson_id) AS conversations,
      (SELECT COUNT(*) FROM kanji_characters k
        JOIN lesson_progress p ON p.lesson_id = k.lesson_id) AS kanji,
      (SELECT COUNT(*) FROM (
        SELECT day FROM quest_rewards
          GROUP BY day HAVING COUNT(*) >= $_questsPerDay)) AS homework,
      (SELECT COUNT(*) FROM xp_transactions
        WHERE source = 'practice') AS practices,
      (SELECT AVG(best_accuracy) FROM lesson_progress) AS score,
      (SELECT COALESCE(SUM(amount), 0) FROM xp_transactions) AS xp
    ''',
    readsFrom: {
      _db.lessonProgress,
      _db.kanaCharacters,
      _db.vocabulary,
      _db.grammarPoints,
      _db.kanjiCharacters,
      _db.dialogues,
      _db.questRewards,
      _db.xpTransactions,
      _db.streakDays,
    },
  );

  Future<LearnerStats> _toStats(QueryRow row) async => LearnerStats(
    lessons: row.read<int>('lessons'),
    perfectLessons: row.read<int>('perfect'),
    hiragana: row.read<int>('hiragana'),
    katakana: row.read<int>('katakana'),
    voiced: row.read<int>('voiced'),
    words: row.read<int>('words'),
    grammarLessons: row.read<int>('grammar'),
    kanji: row.read<int>('kanji'),
    conversations: row.read<int>('conversations'),
    fullHomeworkDays: row.read<int>('homework'),
    level: Level.fromXp(row.read<int>('xp')).number,
    practices: row.read<int>('practices'),
    averageScore: row.readNullable<double>('score'),
    longestStreak: (await _attendance.load()).longestStreak,
  );

  @override
  Stream<LearnerStats> watchStats() => _totals.watchSingle().asyncMap(_toStats);

  @override
  Stream<Map<Achievement, LocalDate>> watchUnlocked() =>
      _db.select(_db.achievementUnlocks).watch().map(_toUnlocked);

  /// Skips names this version does not know, say after a downgrade.
  static Map<Achievement, LocalDate> _toUnlocked(
    List<AchievementUnlockRow> rows,
  ) {
    final known = Achievement.values.asNameMap();
    return {
      for (final row in rows) ?known[row.id]: LocalDate.parse(row.unlockedOn),
    };
  }

  @override
  Future<List<Achievement>> unlockEarned() => _db.transaction(() async {
    final stats = await _toStats(await _totals.getSingle());
    final unlocked = _toUnlocked(
      await _db.select(_db.achievementUnlocks).get(),
    );
    final earned = [
      for (final achievement in Achievement.values)
        if (!unlocked.containsKey(achievement) && achievement.isEarnedBy(stats))
          achievement,
    ];
    final now = _clock();
    for (final achievement in earned) {
      await _db
          .into(_db.achievementUnlocks)
          .insert(
            AchievementUnlocksCompanion.insert(
              id: achievement.name,
              unlockedOn: LocalDate.from(now).iso,
              createdAt: now,
            ),
          );
    }
    return earned;
  });
}

final achievementRepositoryProvider = Provider<AchievementRepository>(
  (ref) => DriftAchievementRepository(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);

final learnerStatsProvider = StreamProvider<LearnerStats>(
  (ref) => ref.watch(achievementRepositoryProvider).watchStats(),
);

final unlockedAchievementsProvider =
    StreamProvider<Map<Achievement, LocalDate>>(
      (ref) => ref.watch(achievementRepositoryProvider).watchUnlocked(),
    );
