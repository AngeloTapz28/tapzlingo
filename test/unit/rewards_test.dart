import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/utils/local_date.dart';
import 'package:tapzlingo/features/gamification/domain/achievement.dart';
import 'package:tapzlingo/features/gamification/domain/attendance.dart';
import 'package:tapzlingo/features/gamification/domain/daily_quest.dart';
import 'package:tapzlingo/features/gamification/domain/lesson_reward.dart';
import 'package:tapzlingo/features/gamification/domain/today_activity.dart';
import 'package:tapzlingo/features/leaderboard/domain/leaderboard.dart';

void main() {
  const today = LocalDate(2026, 3, 1);
  Set<LocalDate> ago(Iterable<int> days) => {
    for (final day in days) today.addDays(-day),
  };
  Iterable<int> range(int from, int to) =>
      Iterable.generate(to - from + 1, (i) => from + i);

  group('absence notes', () {
    test('cover one missed day, which keeps but does not grow the streak', () {
      final before = Attendance(lessonDays: ago([2, 3, 4]));
      expect(before.streakOn(today).length, 0);
      expect(before.daysToExcuse(today), [today.addDays(-1)]);
      final after = Attendance(
        lessonDays: before.lessonDays,
        excusedDays: ago([1]),
      );
      expect(after.streakOn(today).length, 3);
      expect(after.streakOn(today).atRisk, isTrue);
      expect(after.notes, 0);
      expect(after.daysToExcuse(today), isEmpty);
    });

    test('are not wasted when they cannot save the streak', () {
      expect(Attendance(lessonDays: ago([3, 4])).daysToExcuse(today), isEmpty);
    });

    test('nothing to cover today, yesterday or with no lessons', () {
      expect(const Attendance().daysToExcuse(today), isEmpty);
      expect(Attendance(lessonDays: ago([0])).daysToExcuse(today), isEmpty);
      expect(Attendance(lessonDays: ago([1])).daysToExcuse(today), isEmpty);
      // The device clock was moved back.
      expect(Attendance(lessonDays: ago([-3])).daysToExcuse(today), isEmpty);
    });

    test('one is earned every seven days, up to two', () {
      expect(Attendance(lessonDays: ago(range(1, 6))).notes, 1);
      expect(Attendance(lessonDays: ago(range(1, 7))).notes, 2);
      expect(Attendance(lessonDays: ago(range(1, 28))).notes, 2);
      final twoMissed = Attendance(lessonDays: ago(range(3, 9)));
      expect(twoMissed.daysToExcuse(today), hasLength(2));
    });

    test('the longest streak survives a later break', () {
      final card = Attendance(lessonDays: ago([0, 1, ...range(10, 14)]));
      expect(card.longestStreak, 5);
      expect(card.streakOn(today).length, 2);
    });

    test('a streak runs on across an excused day', () {
      final card = Attendance(
        lessonDays: ago([0, 1, 3, 4]),
        excusedDays: ago([2]),
      );
      expect(card.streakOn(today).length, 4);
      expect(card.longestStreak, 4);
    });
  });

  group('daily quests', () {
    test('stop at their target', () {
      const quest = DailyQuest(kind: QuestKind.lessons, done: 5);
      expect((quest.shown, quest.isComplete, quest.progress), (2, true, 1));
    });

    test('are three different ones, vary, and are always possible', () {
      final seen = <QuestKind>{};
      for (final day in range(0, 60)) {
        for (final (hasNew, hasPast) in [
          (true, false), (true, true), (false, true), //
        ]) {
          final kinds = DailyQuest.forDay(
            today.addDays(day),
            TodayActivity(hasNewLessons: hasNew, hasPastLessons: hasPast),
          ).map((quest) => quest.kind).toSet();
          expect(kinds, hasLength(3));
          if (!hasNew) expect(kinds, isNot(contains(QuestKind.newItems)));
          if (!hasPast) expect(kinds, isNot(contains(QuestKind.repeat)));
          seen.addAll(kinds);
        }
      }
      expect(seen, QuestKind.values.toSet());
    });

    test('quest rewards do not count towards the XP quest', () {
      const activity = TodayActivity(xp: 35, studyXp: 25);
      final quest = [
        for (final day in range(0, 3))
          ...DailyQuest.forDay(today.addDays(day), activity),
      ].firstWhere((quest) => quest.kind == QuestKind.xp);
      expect(quest.isComplete, isFalse);
    });
  });

  group('lesson reward', () {
    LessonReward reward(int before, {int xp = 10}) => LessonReward(
      lessonXp: xp,
      perfectBonus: 5,
      quests: const [QuestKind.lessons],
      achievements: const [],
      totalXpBefore: before,
    );

    test('adds up and spots a new level', () {
      expect(reward(0).xp, 20);
      expect(reward(29).newLevel, isNull);
      expect(reward(30).newLevel, 2);
      // One big reward can pass two levels at once.
      expect(reward(30, xp: 100).newLevel, 3);
    });

    test('repeats earn half, rounded up', () {
      expect(LessonReward.baseXp(10, isRepeat: false), 10);
      expect(LessonReward.baseXp(10, isRepeat: true), 5);
      expect(LessonReward.baseXp(5, isRepeat: true), 3);
    });
  });

  test('each achievement unlocks exactly at its target', () {
    LearnerStats all(int value) => LearnerStats(
      lessons: value,
      perfectLessons: value,
      hiragana: value,
      katakana: value,
      voiced: value,
      grammarLessons: value,
      kanji: value,
      conversations: value,
      words: value,
      longestStreak: value,
      fullHomeworkDays: value,
      level: value,
    );
    for (final achievement in Achievement.values) {
      expect(achievement.isEarnedBy(all(achievement.target - 1)), isFalse);
      expect(achievement.isEarnedBy(all(achievement.target)), isTrue);
    }
  });

  test('the leaderboard ranks by XP and the learner wins ties', () {
    const you = LeaderboardEntry(name: 'Zoe', xp: 20, isLearner: true);
    final board = Leaderboard(const [
      LeaderboardEntry(name: 'Ann', xp: 20),
      you,
      LeaderboardEntry(name: 'Ben', xp: 35),
      LeaderboardEntry(name: 'Cy', xp: 0),
    ], isSample: true);
    expect(board.entries.map((entry) => entry.name), [
      'Ben',
      'Zoe',
      'Ann',
      'Cy',
    ]);
    expect((board.rank, board.xpToNextRank), (2, 15));
    expect(Leaderboard(const [you], isSample: true).xpToNextRank, isNull);
  });
}
