import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../gamification/domain/daily_quest.dart';
import '../../../gamification/domain/lesson_reward.dart';
import '../../../gamification/presentation/widgets/achievement_badge.dart';

/// What a finished lesson earned beyond its own XP, revealed line by line.
class RewardList extends StatelessWidget {
  const RewardList({required this.reward, super.key});

  final LessonReward reward;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rows = [
      if (reward.newLevel case final level?)
        _RewardRow(
          icon: Icons.trending_up_rounded,
          color: colors.primarySoft,
          title: 'You reached level $level!',
        ),
      for (final achievement in reward.achievements)
        _RewardRow(
          icon: achievementIcon(achievement),
          color: colors.yolkSoft,
          title: 'Achievement: ${achievement.title}',
          detail: achievement.description,
        ),
      if (reward.perfectBonus > 0)
        _RewardRow(
          icon: Icons.star_rounded,
          color: colors.surface,
          title: 'No mistakes',
          xp: reward.perfectBonus,
        ),
      for (final quest in reward.quests)
        _RewardRow(
          icon: Icons.assignment_turned_in_rounded,
          color: colors.surface,
          title: 'Homework: ${quest.title}',
          xp: DailyQuest.xpReward,
        ),
    ];
    return Column(
      spacing: Space.sm,
      children: [
        for (final (index, row) in rows.indexed)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: context.motion(Motion.reward + Motion.transition * index),
            // Later rows wait longer, so rewards arrive one after another.
            curve: Interval(index / (index + 2), 1, curve: Motion.curve),
            builder: (_, value, child) => Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - value)),
                child: child,
              ),
            ),
            child: row,
          ),
      ],
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({
    required this.icon,
    required this.color,
    required this.title,
    this.detail,
    this.xp,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? detail;
  final int? xp;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.md,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(Corner.control),
        border: Border.all(color: context.colors.ink, width: 2),
      ),
      child: Row(
        spacing: Space.md,
        children: [
          Icon(icon, color: context.colors.text),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium),
                if (detail != null)
                  Text(
                    detail!,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          if (xp != null) Text('+$xp XP', style: context.text.titleSmall),
        ],
      ),
    ),
  );
}
