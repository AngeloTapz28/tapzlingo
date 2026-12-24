import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/utils/local_date.dart';
import 'package:tapzlingo/features/gamification/data/drift_achievement_repository.dart';
import 'package:tapzlingo/features/gamification/data/drift_attendance_repository.dart';
import 'package:tapzlingo/features/gamification/domain/achievement.dart';
import 'package:tapzlingo/features/gamification/domain/daily_quest.dart';
import 'package:tapzlingo/features/gamification/domain/lesson_reward.dart';
import 'package:tapzlingo/features/leaderboard/data/sample_leaderboard_repository.dart';

import '../support/harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  setUp(() async {
    db = memoryDatabase();
    await seed(db);
  });
  tearDown(() => db.close());

  Future<LessonReward> finish(String id, {DateTime? at, double accuracy = 1}) =>
      progressAt(
        db,
        at ?? testNow,
      ).recordLessonCompletion(lessonId: id, xp: 10, accuracy: accuracy);

  Future<int> total() => progressAt(db, testNow).watchTotalXp().first;

  test('a first perfect lesson earns everything it should', () async {
    final reward = await finish('hira-a');
    expect((reward.lessonXp, reward.perfectBonus), (10, 5));
    expect(reward.quests, [QuestKind.perfect]);
    expect(reward.achievements, [
      Achievement.firstLesson,
      Achievement.perfectLesson,
    ]);
    expect(await total(), reward.xp);
  });

  test('quests pay once a day, and again the next day', () async {
    await finish('hira-a');
    final second = await finish('hira-ka');
    // Lesson XP: 15 + 15 = 30, so both remaining quests finish together.
    expect(second.quests, [QuestKind.lessons, QuestKind.xp]);
    expect(second.achievements, [Achievement.homeworkDone]);
    expect((await finish('hira-sa')).quests, isEmpty);
    expect(await db.select(db.questRewards).get(), hasLength(3));

    final tomorrow = testNow.add(const Duration(days: 1));
    expect((await finish('hira-ta', at: tomorrow)).quests, isNotEmpty);
  });

  test('one minute either side of midnight counts as two days', () async {
    await finish('hira-a', at: DateTime(2026, 6, 17, 23, 59));
    await finish('hira-ka', at: DateTime(2026, 6, 18, 0, 1));
    final card = await DriftAttendanceRepository(db, () => testNow).load();
    expect(card.streakOn(const LocalDate(2026, 6, 18)).length, 2);
    final first = await progressAt(
      db,
      testNow,
    ).watchActivity(const LocalDate(2026, 6, 17)).first;
    expect(first.lessons, 1);
  });

  test('a missed day is excused once, and a lesson replaces a note', () async {
    final repository = DriftAttendanceRepository(db, () => testNow);
    final today = LocalDate.from(testNow);
    await finish('hira-a', at: testNow.subtract(const Duration(days: 2)));
    await repository.excuseMissedDays(today);
    await repository.excuseMissedDays(today);
    var card = await repository.load();
    expect(card.excusedDays, {today.addDays(-1)});
    expect(card.streakOn(today).length, 1);

    await repository.stamp(today.addDays(-1));
    card = await repository.load();
    expect(card.excusedDays, isEmpty);
    expect(card.lessonDays, hasLength(2));
  });

  test('a save that fails half-way leaves nothing behind', () async {
    await db.customStatement('DROP TABLE achievement_unlocks');
    await expectLater(finish('hira-a'), throwsA(anything));
    expect(await total(), 0);
    expect(await db.select(db.lessonProgress).get(), isEmpty);
    expect(await db.select(db.streakDays).get(), isEmpty);
    expect(await db.select(db.questRewards).get(), isEmpty);
  });

  test('finishing the whole course unlocks the content achievements', () async {
    final lessons = await db.select(db.lessons).get();
    final earned = <Achievement>[];
    for (final (index, lesson) in lessons.indexed) {
      final reward = await finish(
        lesson.id,
        at: testNow.add(Duration(days: index)),
      );
      earned.addAll(reward.achievements);
    }
    // Each exactly once, and nothing in the list is impossible except a full
    // homework day, which needs two lessons on one day.
    expect(earned.toSet(), hasLength(earned.length));
    expect(earned.toSet(), {
      ...Achievement.values.where((a) => a != Achievement.homeworkDone),
    });
    final repository = DriftAchievementRepository(db, () => testNow);
    final stats = await repository.watchStats().first;
    expect((stats.hiragana, stats.katakana), (46, 46));
    expect((stats.voiced, stats.words), (116, 128));
    expect((stats.grammarLessons, stats.kanji), (12, 60));
    expect(stats.conversations, 10);
    expect(await repository.unlockEarned(), isEmpty);
    expect(await repository.watchUnlocked().first, hasLength(earned.length));
  });

  test('the weekly ranking counts Monday to Sunday only', () async {
    final monday = LocalDate.from(testNow).startOfWeek;
    DateTime at(LocalDate day) => DateTime(day.year, day.month, day.day, 12);
    await finish('hira-a', at: at(monday.addDays(-1)), accuracy: 0.5);
    final before = await total();
    await finish('hira-ka', at: at(monday), accuracy: 0.5);
    await finish('hira-sa', at: at(monday.addDays(6)), accuracy: 0.5);
    final week = await total() - before;

    final repository = SampleLeaderboardRepository(
      progressAt(db, testNow),
      'Aki',
    );
    var previous = <String, int>{};
    for (var i = 0; i < 7; i++) {
      final board = await repository.watchWeek(monday.addDays(i)).first;
      expect(board.isSample, isTrue);
      expect(board.entries.singleWhere((e) => e.isLearner).xp, week);
      final scores = {for (final e in board.entries) e.name: e.xp};
      previous.forEach((name, xp) {
        expect(scores[name], greaterThanOrEqualTo(xp), reason: name);
      });
      previous = scores;
    }
    final next = await repository.watchWeek(monday.addDays(7)).first;
    expect(next.entries.singleWhere((e) => e.isLearner).xp, 0);
  });
}
