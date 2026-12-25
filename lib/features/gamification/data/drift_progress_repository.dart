import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/local_date.dart';
import '../../learn/domain/course.dart';
import '../../practice/data/drift_review_repository.dart';
import '../domain/daily_quest.dart';
import '../domain/lesson_reward.dart';
import '../domain/progress_repository.dart';
import '../domain/today_activity.dart';
import 'drift_achievement_repository.dart';
import 'drift_attendance_repository.dart';

class DriftProgressRepository implements ProgressRepository {
  DriftProgressRepository(this._db, this._clock);

  // Saved with each XP entry, so never change these.
  static const _lessonSource = 'lesson';
  static const _repeatSource = 'repeat';
  static const _perfectSource = 'perfect';
  static const _practiceSource = 'practice';
  static const questSource = 'quest';

  final AppDatabase _db;
  final Clock _clock;

  late final _attendance = DriftAttendanceRepository(_db, _clock);
  late final _achievements = DriftAchievementRepository(_db, _clock);
  late final _reviews = DriftReviewRepository(_db, _clock);

  Selectable<int> _sumXp([Expression<bool>? where]) {
    final total = _db.xpTransactions.amount.sum();
    final query = _db.selectOnly(_db.xpTransactions)..addColumns([total]);
    if (where != null) query.where(where);
    return query.map((row) => row.read(total) ?? 0);
  }

  @override
  Stream<int> watchTotalXp() => _sumXp().watchSingle();

  @override
  Stream<int> watchXpBetween(LocalDate first, LocalDate last) =>
      _sumXp(_db.xpTransactions.earnedOn.isBetweenValues(first.iso, last.iso))
          .watchSingle();

  @override
  Stream<Map<LocalDate, int>> watchDailyXp(LocalDate first, LocalDate last) {
    final entries = _db.xpTransactions;
    final total = entries.amount.sum();
    final query = _db.selectOnly(entries)
      ..addColumns([entries.earnedOn, total])
      ..where(entries.earnedOn.isBetweenValues(first.iso, last.iso))
      ..groupBy([entries.earnedOn]);
    return query.watch().map(
      (rows) => {
        for (final row in rows)
          LocalDate.parse(row.read(entries.earnedOn)!): row.read(total) ?? 0,
      },
    );
  }

  @override
  Stream<TodayActivity> watchActivity(LocalDate day) =>
      _activity(day).watchSingle();

  Selectable<TodayActivity> _activity(LocalDate day) => _db
      .customSelect(
        '''
        SELECT
          COALESCE(SUM(amount), 0) AS xp,
          COALESCE(SUM(amount) FILTER (WHERE source <> '$questSource'), 0)
            AS study_xp,
          COUNT(*) FILTER (WHERE source IN ('$_lessonSource', '$_repeatSource'))
            AS lessons,
          COUNT(*) FILTER (WHERE source = '$_repeatSource') AS repeats,
          COUNT(*) FILTER (WHERE source = '$_perfectSource') AS perfect,
          COUNT(*) FILTER (WHERE source = '$_practiceSource') AS practices,
          (SELECT COUNT(*) FROM lesson_progress p
            JOIN (
              SELECT lesson_id FROM kana_characters
              UNION ALL SELECT lesson_id FROM vocabulary
              UNION ALL SELECT lesson_id FROM kanji_characters
              UNION ALL SELECT lesson_id FROM sound_words
            ) item ON item.lesson_id = p.lesson_id
            WHERE p.first_completed_on = ?1) AS items,
          EXISTS (SELECT 1 FROM lessons l
            LEFT JOIN lesson_progress p ON p.lesson_id = l.id
            WHERE (p.lesson_id IS NULL OR p.first_completed_on = ?1)
              -- These lessons bring no new characters or words.
              AND l.id NOT IN (SELECT lesson_id FROM grammar_points
                UNION ALL SELECT lesson_id FROM dialogues)) AS has_new,
          EXISTS (SELECT 1 FROM lesson_progress
            WHERE first_completed_on < ?1) AS has_past
        FROM xp_transactions WHERE earned_on = ?1
        ''',
        variables: [Variable.withString(day.iso)],
        readsFrom: {
          _db.xpTransactions,
          _db.kanaCharacters,
          _db.vocabulary,
          _db.lessons,
          _db.grammarPoints,
          _db.dialogues,
          _db.kanjiCharacters,
          _db.soundWords,
          _db.lessonProgress,
        },
      )
      .map(
        (row) => TodayActivity(
          xp: row.read<int>('xp'),
          studyXp: row.read<int>('study_xp'),
          lessons: row.read<int>('lessons'),
          repeats: row.read<int>('repeats'),
          perfect: row.read<int>('perfect'),
          practices: row.read<int>('practices'),
          newItems: row.read<int>('items'),
          hasNewLessons: row.read<bool>('has_new'),
          hasPastLessons: row.read<bool>('has_past'),
        ),
      );

  @override
  Stream<List<LearnedItem>> watchRecentItems({int limit = 10}) {
    return _db
        .customSelect(
          '''
          SELECT item.japanese, item.meaning, item.speech
          FROM lesson_progress p
          JOIN (
            SELECT lesson_id, position, character AS japanese,
              romaji AS meaning, character AS speech FROM kana_characters
            UNION ALL
            SELECT lesson_id, position, japanese, english,
              replace(reading, ' ', '') FROM vocabulary
            UNION ALL
            -- A kanji is heard in its first word, as in its lesson.
            SELECT k.lesson_id, k.position, k.character, k.meaning,
              (SELECT w.reading FROM kanji_words w
                WHERE w.character = k.character ORDER BY w.position LIMIT 1)
              FROM kanji_characters k
            UNION ALL
            SELECT lesson_id, position, japanese, english, japanese
              FROM sound_words
          ) item ON item.lesson_id = p.lesson_id
          ORDER BY p.first_completed_on DESC, p.updated_at DESC, item.position
          LIMIT ?1
          ''',
          variables: [Variable.withInt(limit)],
          readsFrom: {
            _db.kanaCharacters,
            _db.vocabulary,
            _db.kanjiCharacters,
            _db.soundWords,
            _db.lessonProgress,
          },
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              LearnedItem(
                row.read<String>('japanese'),
                row.read<String>('meaning'),
                speech: row.read<String>('speech'),
              ),
          ],
        );
  }

  @override
  Future<LessonReward> recordLessonCompletion({
    required String lessonId,
    required int xp,
    required double accuracy,
    Map<String, bool> results = const {},
  }) {
    final now = _clock();
    final today = LocalDate.from(now);
    return _db.transaction(() async {
      final totalXpBefore = await _sumXp().getSingle();
      final isRepeat = await _saveProgress(lessonId, accuracy, now);
      final lessonXp = LessonReward.baseXp(xp, isRepeat: isRepeat);
      final bonus = accuracy >= 1 ? LessonReward.perfectXp : 0;
      await _addXp(lessonXp, isRepeat ? _repeatSource : _lessonSource, now);
      if (bonus > 0) await _addXp(bonus, _perfectSource, now);
      await _attendance.stamp(today);
      await _reviews.enrol(today.addDays(1));
      await _reviews.record(results);
      final quests = await _payQuests(today, now);
      return LessonReward(
        lessonXp: lessonXp,
        perfectBonus: bonus,
        quests: quests,
        achievements: await _achievements.unlockEarned(),
        totalXpBefore: totalXpBefore,
        isRepeat: isRepeat,
      );
    });
  }

  @override
  Future<LessonReward> recordPractice({
    required int xp,
    required Map<String, bool> results,
  }) {
    final now = _clock();
    final today = LocalDate.from(now);
    return _db.transaction(() async {
      final totalXpBefore = await _sumXp().getSingle();
      await _addXp(xp, _practiceSource, now);
      await _attendance.stamp(today);
      await _reviews.record(results);
      final quests = await _payQuests(today, now);
      return LessonReward(
        lessonXp: xp,
        perfectBonus: 0,
        quests: quests,
        achievements: await _achievements.unlockEarned(),
        totalXpBefore: totalXpBefore,
      );
    });
  }

  /// Returns whether the lesson had been finished before.
  Future<bool> _saveProgress(
    String lessonId,
    double accuracy,
    DateTime now,
  ) async {
    final previous = await (_db.select(
      _db.lessonProgress,
    )..where((row) => row.lessonId.equals(lessonId))).getSingleOrNull();
    await _db
        .into(_db.lessonProgress)
        .insertOnConflictUpdate(
          LessonProgressCompanion.insert(
            lessonId: lessonId,
            firstCompletedOn:
                previous?.firstCompletedOn ?? LocalDate.from(now).iso,
            bestAccuracy: max(accuracy, previous?.bestAccuracy ?? 0),
            completions: (previous?.completions ?? 0) + 1,
            updatedAt: now,
          ),
        );
    return previous != null;
  }

  Future<void> _addXp(int amount, String source, DateTime now) => _db
      .into(_db.xpTransactions)
      .insert(
        XpTransactionsCompanion.insert(
          id: const Uuid().v4(),
          amount: amount,
          source: source,
          earnedOn: LocalDate.from(now).iso,
          createdAt: now,
        ),
      );

  /// Pays for quests this lesson completed. Paying at once, rather than when
  /// the learner asks, means no reward is ever lost at midnight.
  Future<List<QuestKind>> _payQuests(LocalDate today, DateTime now) async {
    final paid = await (_db.select(
      _db.questRewards,
    )..where((row) => row.day.equals(today.iso))).get();
    final names = {for (final row in paid) row.quest};
    final quests = DailyQuest.forDay(today, await _activity(today).getSingle());
    final finished = [
      for (final quest in quests)
        if (quest.isComplete && !names.contains(quest.kind.name)) quest.kind,
    ];
    for (final quest in finished) {
      await _db
          .into(_db.questRewards)
          .insert(
            QuestRewardsCompanion.insert(
              day: today.iso,
              quest: quest.name,
              createdAt: now,
            ),
          );
      await _addXp(DailyQuest.xpReward, questSource, now);
    }
    return finished;
  }
}

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => DriftProgressRepository(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);

final totalXpProvider = StreamProvider<int>(
  (ref) => ref.watch(progressRepositoryProvider).watchTotalXp(),
);

final todayActivityProvider = StreamProvider<TodayActivity>(
  (ref) => ref
      .watch(progressRepositoryProvider)
      .watchActivity(ref.watch(todayProvider)),
);

final recentItemsProvider = StreamProvider<List<LearnedItem>>(
  (ref) => ref.watch(progressRepositoryProvider).watchRecentItems(),
);

/// XP per day for the week starting on the given Monday.
final weekXpProvider = StreamProvider.autoDispose
    .family<Map<LocalDate, int>, LocalDate>(
      (ref, monday) => ref
          .watch(progressRepositoryProvider)
          .watchDailyXp(monday, monday.addDays(6)),
    );
