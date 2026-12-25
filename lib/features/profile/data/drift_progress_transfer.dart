import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/local_date.dart';
import '../../gamification/data/drift_achievement_repository.dart';
import '../../gamification/data/drift_progress_repository.dart';
import '../../practice/data/drift_review_repository.dart';
import '../../practice/data/speed_record_repository.dart';
import '../../practice/domain/review_state.dart';
import '../../stories/data/story_repository.dart';
import '../domain/learner.dart';
import '../domain/progress_file.dart';
import 'drift_learner_repository.dart';

class _Progress implements ProgressFile {
  const _Progress({
    required this.savedAt,
    required this.user,
    required this.settings,
    required this.lessons,
    required this.xp,
    required this.days,
    required this.quests,
    required this.achievements,
    required this.reviews,
  });

  final DateTime savedAt;
  final UserRow user;
  final List<SettingRow> settings;
  final List<LessonProgressRow> lessons;
  final List<XpRow> xp;
  final List<StreakDayRow> days;
  final List<QuestRewardRow> quests;
  final List<AchievementUnlockRow> achievements;
  final List<ReviewRow> reviews;

  @override
  ProgressSummary get summary => ProgressSummary(
    name: user.name,
    savedAt: savedAt,
    lessons: lessons.length,
    xp: xp.fold(0, (total, row) => total + row.amount),
  );
}

class DriftProgressTransfer implements ProgressTransfer {
  DriftProgressTransfer(this._db, this._clock);

  static const _app = 'tapzlingo';

  /// Raise this if older versions could no longer read the file correctly.
  /// The rows are saved under their column names, so renaming a column of a
  /// learner table needs a new version, and a way to read the old one.
  static const _version = 1;

  final AppDatabase _db;
  final Clock _clock;

  late final _reviews = DriftReviewRepository(_db, _clock);
  late final _achievements = DriftAchievementRepository(_db, _clock);

  @override
  Future<Uint8List> export() => _db.transaction(() async {
    final settings = await _db.select(_db.settings).get();
    return utf8.encode(
      jsonEncode({
        'app': _app,
        'version': _version,
        'savedAt': _clock().toIso8601String(),
        'user': await _db.select(_db.users).getSingle(),
        'settings': [
          for (final row in settings)
            if (_moves(row)) row,
        ],
        'lessons': await _db.select(_db.lessonProgress).get(),
        'xp': await _db.select(_db.xpTransactions).get(),
        'days': await _db.select(_db.streakDays).get(),
        'quests': await _db.select(_db.questRewards).get(),
        'achievements': await _db.select(_db.achievementUnlocks).get(),
        'reviews': await _db.select(_db.reviewSchedules).get(),
      }, toEncodable: (row) => (row! as DataClass).toJson()),
    );
  });

  @override
  ProgressFile read(Uint8List bytes) {
    try {
      final file = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      _check(file['app'] == _app);
      if (file['version'] as int > _version) {
        throw const NewerProgressException();
      }
      List<T> rows<T>(String name, T Function(Map<String, dynamic>) read) => [
        for (final row in file[name] as List) read(row as Map<String, dynamic>),
      ];
      final progress = _Progress(
        savedAt: DateTime.parse(file['savedAt'] as String),
        user: UserRow.fromJson(file['user'] as Map<String, dynamic>),
        settings: rows('settings', SettingRow.fromJson),
        lessons: rows('lessons', LessonProgressRow.fromJson),
        xp: rows('xp', XpRow.fromJson),
        days: rows('days', StreakDayRow.fromJson),
        quests: rows('quests', QuestRewardRow.fromJson),
        achievements: rows('achievements', AchievementUnlockRow.fromJson),
        reviews: rows('reviews', ReviewRow.fromJson),
      );
      _checkValues(progress);
      return progress;
    } on NewerProgressException {
      rethrow;
    } on Object {
      // Anything can be wrong with a file from outside.
      throw const UnreadableProgressException();
    }
  }

  static bool _moves(SettingRow row) =>
      row.key == SpeedRecordRepository.key ||
      row.key.startsWith(StoryRepository.prefix) ||
      DriftLearnerRepository.movedSettings.contains(row.key);

  static void _check(bool isRight) {
    if (!isRight) throw const UnreadableProgressException();
  }

  /// A wrong value would be read again at every start, so none may get in.
  static void _checkValues(_Progress file) {
    _check(
      file.user.name.trim().isNotEmpty &&
          file.user.name.characters.length <= LearnerProfile.maxNameLength,
    );
    for (final row in file.lessons) {
      _checkDay(row.firstCompletedOn);
      _check(row.bestAccuracy >= 0 && row.bestAccuracy <= 1);
      _check(row.completions > 0);
    }
    for (final row in file.xp) {
      _checkDay(row.earnedOn);
      _check(row.amount >= 0 && row.amount <= 1000);
    }
    for (final row in file.days) {
      _checkDay(row.day);
    }
    for (final row in file.quests) {
      _checkDay(row.day);
    }
    for (final row in file.achievements) {
      _checkDay(row.unlockedOn);
    }
    for (final row in file.reviews) {
      _checkDay(row.dueOn);
      _check(row.step >= 0 && row.step < ReviewState.gaps.length);
      _check(row.mistakes >= 0);
    }
  }

  /// Adding no days turns 31 February into a real date, which shows it up.
  static void _checkDay(String iso) =>
      _check(LocalDate.parse(iso).addDays(0).iso == iso);

  @override
  Future<void> add(ProgressFile file) => _db.transaction(() async {
    final progress = file as _Progress;
    await _addUser(progress.user);
    await _addSettings(progress.settings);
    await _addLessons(progress.lessons);
    // Needs to know which quests were paid here, so it goes before them.
    await _addXp(progress.xp, progress.quests);
    await _db.batch(
      (batch) => batch.insertAll(
        _db.questRewards,
        progress.quests,
        mode: InsertMode.insertOrIgnore,
      ),
    );
    await _addDays(progress.days);
    await _addAchievements(progress.achievements);
    await _addReviews(progress.reviews);
    // For lessons that this version teaches more in than the other one.
    await _reviews.enrol(LocalDate.from(_clock()));
    await _achievements.unlockEarned();
  });

  /// The name chosen last wins. The one every learner starts with does not
  /// count as chosen.
  Future<void> _addUser(UserRow theirs) async {
    final ours = await _db.select(_db.users).getSingle();
    bool isChosen(UserRow user) => user.updatedAt.isAfter(user.createdAt);
    if (!isChosen(theirs)) return;
    if (isChosen(ours) && !theirs.updatedAt.isAfter(ours.updatedAt)) return;
    await _db
        .update(_db.users)
        .write(
          UsersCompanion(
            name: Value(theirs.name),
            updatedAt: Value(theirs.updatedAt),
          ),
        );
  }

  Future<void> _addSettings(List<SettingRow> theirs) async {
    final ours = {
      for (final row in await _db.select(_db.settings).get()) row.key: row,
    };
    bool isBetter(SettingRow row) => switch (ours[row.key]) {
      null => true,
      final mine when row.key == SpeedRecordRepository.key =>
        SpeedRecordRepository.scoreIn(row.value) >
            SpeedRecordRepository.scoreIn(mine.value),
      final mine => mine.updatedAt.isBefore(row.updatedAt),
    };
    await _put(_db.settings, [
      for (final row in theirs)
        // A file must not be able to change anything else, such as which
        // lessons are thought to be imported.
        if (_moves(row) && isBetter(row)) row,
    ]);
  }

  Future<void> _addLessons(List<LessonProgressRow> theirs) async {
    final ours = {
      for (final row in await _db.select(_db.lessonProgress).get())
        row.lessonId: row,
    };
    await _put(_db.lessonProgress, [
      for (final row in theirs)
        if (ours[row.lessonId] case final mine?)
          LessonProgressRow(
            lessonId: row.lessonId,
            firstCompletedOn: _earlier(
              mine.firstCompletedOn,
              row.firstCompletedOn,
            ),
            bestAccuracy: max(mine.bestAccuracy, row.bestAccuracy),
            // Not the sum: the same file may be loaded twice.
            completions: max(mine.completions, row.completions),
            updatedAt: mine.updatedAt.isAfter(row.updatedAt)
                ? mine.updatedAt
                : row.updatedAt,
          )
        else
          row,
    ]);
  }

  /// Every entry has its own id, so none is counted twice. Homework finished
  /// on both devices on the same day is still only paid once.
  Future<void> _addXp(List<XpRow> theirs, List<QuestRewardRow> quests) async {
    final ours = await _db.select(_db.xpTransactions).get();
    final ids = {for (final row in ours) row.id};
    bool isQuest(XpRow row) =>
        row.source == DriftProgressRepository.questSource;
    final paid = <String, int>{};
    for (final row in ours.where(isQuest)) {
      paid.update(row.earnedOn, (count) => count + 1, ifAbsent: () => 1);
    }
    final finished = <String, Set<String>>{};
    for (final row in [
      ...await _db.select(_db.questRewards).get(),
      ...quests,
    ]) {
      finished.putIfAbsent(row.day, () => {}).add(row.quest);
    }
    final added = <XpRow>[];
    for (final row in theirs) {
      if (!ids.add(row.id)) continue;
      if (isQuest(row)) {
        final count = paid[row.earnedOn] ?? 0;
        if (count >= (finished[row.earnedOn]?.length ?? 0)) continue;
        paid[row.earnedOn] = count + 1;
      }
      added.add(row);
    }
    await _put(_db.xpTransactions, added);
  }

  /// A lesson always wins over an absence note for the same day.
  Future<void> _addDays(List<StreakDayRow> theirs) async {
    final studied = {
      for (final row in await _db.select(_db.streakDays).get())
        if (!row.excused) row.day,
    };
    await _put(_db.streakDays, [
      for (final row in theirs)
        if (!studied.contains(row.day)) row,
    ]);
  }

  Future<void> _addAchievements(List<AchievementUnlockRow> theirs) async {
    final ours = {
      for (final row in await _db.select(_db.achievementUnlocks).get())
        row.id: row.unlockedOn,
    };
    await _put(_db.achievementUnlocks, [
      for (final row in theirs)
        if ((ours[row.id] ?? '9999').compareTo(row.unlockedOn) > 0) row,
    ]);
  }

  Future<void> _addReviews(List<ReviewRow> theirs) async {
    final ours = {
      for (final row in await _db.select(_db.reviewSchedules).get())
        row.itemId: row,
    };
    await _put(_db.reviewSchedules, [
      for (final row in theirs)
        if (ours[row.itemId] case final mine?)
          _known(mine, row).copyWith(mistakes: max(mine.mistakes, row.mistakes))
        else
          row,
    ]);
  }

  /// The device where it is remembered best, unless it was missed since.
  static ReviewRow _known(ReviewRow mine, ReviewRow theirs) {
    final (newer, older) = theirs.updatedAt.isAfter(mine.updatedAt)
        ? (theirs, mine)
        : (mine, theirs);
    return newer.isMissed || newer.step >= older.step ? newer : older;
  }

  static String _earlier(String a, String b) => a.compareTo(b) <= 0 ? a : b;

  Future<void> _put<T extends Table, D>(
    TableInfo<T, D> table,
    List<Insertable<D>> rows,
  ) => _db.batch(
    (batch) => batch.insertAll(table, rows, mode: InsertMode.insertOrReplace),
  );
}

final progressTransferProvider = Provider<ProgressTransfer>(
  (ref) => DriftProgressTransfer(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);
