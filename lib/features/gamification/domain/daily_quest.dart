import '../../../core/utils/local_date.dart';
import 'today_activity.dart';

enum QuestKind {
  lessons('Complete 2 lessons', 2),
  newItems('Learn 5 characters or words', 5),
  perfect('Finish a perfect lesson', 1),
  xp('Earn 30 XP by studying', 30),
  repeat('Repeat a finished lesson', 1),
  practice('Finish a practice session', 1);

  const QuestKind(this.title, this.target);

  final String title;
  final int target;
}

/// A daily quest. Progress comes straight from today's recorded activity, so
/// it cannot drift out of step with what the learner did.
class DailyQuest {
  const DailyQuest({required this.kind, required this.done});

  static const xpReward = 5;

  /// Three quests that change from day to day. The choice depends only on the
  /// date and on what is possible, so it stays the same all day.
  static List<DailyQuest> forDay(LocalDate day, TodayActivity activity) {
    final number = day.dayNumber;
    final kinds = [
      QuestKind.lessons,
      if (number.isEven && activity.hasNewLessons)
        QuestKind.newItems
      else
        QuestKind.perfect,
      if ((number ~/ 2).isOdd && activity.hasPastLessons)
        (number ~/ 4).isEven ? QuestKind.repeat : QuestKind.practice
      else
        QuestKind.xp,
    ];
    return [
      for (final kind in kinds)
        DailyQuest(
          kind: kind,
          done: switch (kind) {
            QuestKind.lessons => activity.lessons,
            QuestKind.newItems => activity.newItems,
            QuestKind.perfect => activity.perfect,
            // Quest rewards do not count, or quests would complete each other.
            QuestKind.xp => activity.studyXp,
            QuestKind.repeat => activity.repeats,
            QuestKind.practice => activity.practices,
          },
        ),
    ];
  }

  final QuestKind kind;
  final int done;

  String get title => kind.title;
  int get target => kind.target;
  int get shown => done > target ? target : done;
  bool get isComplete => done >= target;
  double get progress => shown / target;
}
