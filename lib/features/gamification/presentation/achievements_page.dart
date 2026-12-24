import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/utils/local_date.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/section_page.dart';
import '../../../core/widgets/status_views.dart';
import '../data/drift_achievement_repository.dart';
import '../domain/achievement.dart';
import 'widgets/achievement_badge.dart';

class AchievementsPage extends ConsumerWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(learnerStatsProvider);
    final unlocked = ref.watch(unlockedAchievementsProvider);
    if (stats.hasError || unlocked.hasError) {
      return MessageView(
        title: 'Your achievements could not be loaded',
        message: 'Nothing you have earned is lost. Try loading them again.',
        actionLabel: 'Try again',
        onAction: () => ref
          ..invalidate(learnerStatsProvider)
          ..invalidate(unlockedAchievementsProvider),
      );
    }
    if (!stats.hasValue || !unlocked.hasValue) return const PageSkeleton();
    final earned = unlocked.requireValue;
    // Earned ones first, each group in its own order.
    final ordered = [
      ...Achievement.values.where(earned.containsKey),
      ...Achievement.values.where((a) => !earned.containsKey(a)),
    ];
    return SectionPage(
      title: '${earned.length} of ${Achievement.values.length} achievements',
      backLabel: 'Profile',
      backPath: '/profile',
      children: [
        for (final achievement in ordered)
          _AchievementTile(
            achievement: achievement,
            unlockedOn: earned[achievement],
            value: achievement.valueIn(stats.requireValue),
          ),
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.achievement,
    required this.unlockedOn,
    required this.value,
  });

  final Achievement achievement;
  final LocalDate? unlockedOn;
  final int value;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.textMuted,
    );
    final target = achievement.target;
    final shown = value > target ? target : value;
    return AppCard(
      padding: const EdgeInsets.all(Space.lg),
      child: Row(
        children: [
          AchievementBadge(
            achievement: achievement,
            isUnlocked: unlockedOn != null,
          ),
          const SizedBox(width: Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(achievement.title, style: context.text.titleMedium),
                Text(achievement.description, style: muted),
                const SizedBox(height: Space.xs),
                if (unlockedOn case final day?)
                  Text(
                    'Earned on ${MaterialLocalizations.of(context).formatShortDate(DateTime(day.year, day.month, day.day))}',
                    style: context.text.labelMedium?.copyWith(
                      color: context.colors.primary,
                    ),
                  )
                else if (target > 1)
                  Row(
                    spacing: Space.md,
                    children: [
                      Expanded(
                        child: ProgressBar(
                          value: shown / target,
                          height: 8,
                          color: context.colors.accent,
                          label: '${achievement.title}, $shown of $target',
                        ),
                      ),
                      Text('$shown/$target', style: muted),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The short version on the profile page.
class AchievementsCard extends ConsumerWidget {
  const AchievementsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earned = ref.watch(unlockedAchievementsProvider).value ?? const {};
    return AppCard(
      title: 'Achievements',
      action: TextButton(
        onPressed: () => context.go('/profile/achievements'),
        child: const Text('See all'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${earned.length} of ${Achievement.values.length} earned',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          const SizedBox(height: Space.md),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final achievement in Achievement.values)
                Semantics(
                  label:
                      '${achievement.title}, '
                      '${earned.containsKey(achievement) ? 'earned' : 'locked'}',
                  child: AchievementBadge(
                    achievement: achievement,
                    isUnlocked: earned.containsKey(achievement),
                    size: 48,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
