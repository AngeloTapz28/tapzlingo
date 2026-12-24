import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../gamification/presentation/widgets/day_stamp.dart';
import '../../../profile/presentation/goal_dialog.dart';
import '../../domain/dashboard.dart';

class GoalCard extends StatelessWidget {
  const GoalCard({required this.dashboard, super.key});

  final Dashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final goal = dashboard.goal;
    final earned = dashboard.activity.xp;
    final left = goal.xp - earned;
    return AppCard(
      title: 'Daily goal',
      action: TextButton(
        onPressed: () => showGoalDialog(context),
        child: const Text('Change'),
      ),
      child: Row(
        children: [
          Container(
            width: 94,
            height: 94,
            padding: const EdgeInsets.all(5),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: dashboard.goalProgress),
              duration: context.motion(Motion.reward),
              curve: Motion.curve,
              builder: (context, value, child) => Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: value,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    color: colors.accent,
                    backgroundColor: colors.muted,
                    semanticsLabel: 'Daily goal, $earned of ${goal.xp} XP',
                  ),
                  child!,
                ],
              ),
              child: Center(
                child: Icon(
                  dashboard.goalReached
                      ? Icons.check_rounded
                      : Icons.bolt_rounded,
                  size: 34,
                  color: colors.accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$earned / ${goal.xp} XP',
                  style: context.text.headlineSmall,
                ),
                Text(
                  dashboard.goalReached
                      ? 'Goal reached. Well done!'
                      : '$left XP to go today',
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// An attendance card. The stamp is a hanamaru, the flower mark Japanese
/// teachers draw on good work.
class StreakCard extends StatelessWidget {
  const StreakCard({required this.dashboard, super.key});

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  final Dashboard dashboard;

  DayMark _mark(LocalDate day) => dashboard.attendance.lessonDays.contains(day)
      ? DayMark.stamped
      : dashboard.attendance.excusedDays.contains(day)
      ? DayMark.excused
      : DayMark.none;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final streak = dashboard.streak;
    final monday = dashboard.today.startOfWeek;
    return AppCard(
      title: streak.length == 0
          ? 'Your attendance card'
          : '${streak.length}-day streak',
      action: TextButton(
        onPressed: () => context.go('/home/attendance'),
        child: const Text('Calendar'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _WeekDay(
                    letter: _letters[i],
                    mark: _mark(monday.addDays(i)),
                    isToday: monday.addDays(i) == dashboard.today,
                  ),
                ),
            ],
          ),
          const SizedBox(height: Space.md),
          Text(
            streak.length == 0
                ? 'Finish a lesson to earn your first flower stamp.'
                : streak.activeToday
                ? 'Today is stamped. See you tomorrow!'
                : 'Study today to keep it going.',
            style: context.text.bodyMedium?.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.letter,
    required this.mark,
    required this.isToday,
  });

  final String letter;
  final DayMark mark;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: Column(
        children: [
          Text(
            letter,
            style: context.text.labelMedium?.copyWith(
              color: isToday ? colors.text : colors.textMuted,
            ),
          ),
          const SizedBox(height: Space.xs),
          DayStamp(mark: mark, size: 34, isToday: isToday),
        ],
      ),
    );
  }
}

class LevelCard extends StatelessWidget {
  const LevelCard({required this.dashboard, super.key});

  final Dashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final level = dashboard.level;
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.textMuted,
    );
    return AppCard(
      title: 'Level ${level.number}',
      action: Text(
        '${dashboard.totalXp} XP total',
        style: context.text.titleSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProgressBar(
            value: level.progress,
            label:
                '${level.xpIntoLevel} of ${level.xpForLevel} XP '
                'towards level ${level.number + 1}',
          ),
          const SizedBox(height: Space.sm),
          Text(
            '${level.xpToNext} XP to level ${level.number + 1}',
            style: muted,
          ),
        ],
      ),
    );
  }
}
