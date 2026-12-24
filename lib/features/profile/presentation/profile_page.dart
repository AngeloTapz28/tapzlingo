import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_scroll.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/status_views.dart';
import '../../gamification/data/drift_achievement_repository.dart';
import '../../gamification/domain/achievement.dart';
import '../../gamification/presentation/achievements_page.dart';
import '../../home/domain/dashboard.dart';
import '../../home/presentation/dashboard_provider.dart';
import 'widgets/activity_card.dart';
import 'widgets/edit_profile_dialog.dart';
import 'widgets/learner_avatar.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final stats = ref.watch(learnerStatsProvider);
    if (dashboard.hasError || stats.hasError) {
      return MessageView(
        title: 'Your profile could not be loaded',
        message: 'Nothing you have learned is lost. Try loading it again.',
        actionLabel: 'Try again',
        onAction: () {
          retryDashboard(ref);
          ref.invalidate(learnerStatsProvider);
        },
      );
    }
    if (!dashboard.hasValue || !stats.hasValue) return const PageSkeleton();
    return _ProfileView(
      dashboard: dashboard.requireValue,
      stats: stats.requireValue,
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({required this.dashboard, required this.stats});

  final Dashboard dashboard;
  final LearnerStats stats;

  @override
  Widget build(BuildContext context) {
    final d = dashboard;
    final isWide = ScreenSize.of(context) == ScreenSize.expanded;
    final activity = ActivityCard(
      today: d.today,
      firstDay: d.attendance.firstDay,
      goal: d.goal.xp,
    );
    return PageScroll(
      maxWidth: 960,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          _Header(dashboard: d),
          _Figures(dashboard: d, stats: stats),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.lg,
              children: [
                Expanded(child: activity),
                const Expanded(child: AchievementsCard()),
              ],
            )
          else ...[
            activity,
            const AchievementsCard(),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.dashboard});

  final Dashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final level = dashboard.level;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const LearnerAvatar(size: 84),
            const SizedBox(width: Space.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dashboard.profile.name,
                    style: context.text.headlineMedium,
                  ),
                  Text(
                    'Level ${level.number}',
                    style: context.text.bodyLarge?.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  ProgressBar(
                    value: level.progress,
                    height: 8,
                    label: '${level.xpToNext} XP to level ${level.number + 1}',
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Space.sm),
        Wrap(
          spacing: Space.sm,
          children: [
            TextButton.icon(
              onPressed: () =>
                  showEditProfile(context, name: dashboard.profile.name),
              icon: const Icon(Icons.edit_rounded),
              label: const Text('Edit profile'),
            ),
            TextButton.icon(
              onPressed: () => context.go('/profile/settings'),
              icon: const Icon(Icons.settings_rounded),
              label: const Text('Settings'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Figures extends StatelessWidget {
  const _Figures({required this.dashboard, required this.stats});

  final Dashboard dashboard;
  final LearnerStats stats;

  @override
  Widget build(BuildContext context) {
    final score = stats.averageScore;
    final figures = [
      ('Total XP', '${dashboard.totalXp}'),
      ('Day streak', '${dashboard.streak.length}'),
      ('Lessons finished', '${stats.lessons}'),
      ('Perfect lessons', '${stats.perfectLessons}'),
      (
        'Characters learned',
        '${stats.hiragana + stats.katakana + stats.voiced + stats.kanji}',
      ),
      ('Words learned', '${stats.words}'),
      ('Practice sessions', '${stats.practices}'),
      ('Average best score', score == null ? '–' : '${(score * 100).round()}%'),
    ];
    final columns = ScreenSize.of(context) == ScreenSize.compact ? 2 : 4;
    return Column(
      spacing: Space.md,
      children: [
        for (var row = 0; row < figures.length; row += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.md,
              children: [
                for (final (label, value) in figures.skip(row).take(columns))
                  Expanded(child: _Figure(label, value)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: AppCard(
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: context.text.headlineSmall),
          Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ],
      ),
    ),
  );
}
