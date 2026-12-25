import 'achievement.dart';
import 'daily_quest.dart';
import 'level.dart';

/// Everything one finished lesson earned.
class LessonReward {
  const LessonReward({
    required this.lessonXp,
    required this.perfectBonus,
    required this.quests,
    required this.achievements,
    required this.totalXpBefore,
    this.isRepeat = false,
  });

  /// Extra XP for a lesson without a single mistake.
  static const perfectXp = 5;

  /// Repeating a lesson is good practice, but earns half: otherwise replaying
  /// the shortest one would beat learning anything new.
  static int baseXp(int lessonXp, {required bool isRepeat}) =>
      isRepeat ? (lessonXp / 2).ceil() : lessonXp;

  final int lessonXp;
  final int perfectBonus;
  final List<QuestKind> quests;
  final List<Achievement> achievements;
  final int totalXpBefore;

  /// Whether the lesson had been finished before.
  final bool isRepeat;

  int get questXp => quests.length * DailyQuest.xpReward;
  int get xp => lessonXp + perfectBonus + questXp;

  /// The level just reached, or null if it did not change.
  int? get newLevel {
    final after = Level.fromXp(totalXpBefore + xp).number;
    return after > Level.fromXp(totalXpBefore).number ? after : null;
  }
}
