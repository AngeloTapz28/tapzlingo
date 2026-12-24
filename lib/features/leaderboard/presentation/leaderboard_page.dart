import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_theme.dart';
import '../../../core/design/tokens.dart';
import '../../../core/utils/clock.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_scroll.dart';
import '../../../core/widgets/status_views.dart';
import '../../profile/presentation/widgets/learner_avatar.dart';
import '../data/sample_leaderboard_repository.dart';
import '../domain/leaderboard.dart';

class LeaderboardPage extends ConsumerWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(leaderboardProvider)) {
        AsyncValue(:final value?) => _LeaderboardView(
          board: value,
          daysLeft: 8 - ref.watch(todayProvider).weekday,
        ),
        AsyncError() => MessageView(
          title: 'The leaderboard could not be loaded',
          message: 'Your XP is safe. Try loading it again.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(leaderboardProvider),
        ),
        _ => const PageSkeleton(),
      };
}

class _LeaderboardView extends StatelessWidget {
  const _LeaderboardView({required this.board, required this.daysLeft});

  final Leaderboard board;

  /// Including today.
  final int daysLeft;

  String get _advice {
    final toNext = board.xpToNextRank;
    if (toNext == null) return 'You are at the top. Keep it up!';
    final ahead = board.entries[board.learnerIndex - 1].name;
    return 'Earn $toNext XP to pass $ahead.';
  }

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodyLarge?.copyWith(
      color: context.colors.textMuted,
    );
    return PageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'This week\'s ranking',
                  style: context.text.headlineMedium,
                ),
              ),
              Text(
                daysLeft == 1 ? 'Last day' : '$daysLeft days left',
                style: muted,
              ),
            ],
          ),
          if (board.isSample) const _SampleNotice(),
          AppCard(
            title: 'You are number ${board.rank}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_advice, style: muted),
                const SizedBox(height: Space.md),
                FilledButton(
                  onPressed: () => context.go('/learn'),
                  child: const Text('Earn XP'),
                ),
              ],
            ),
          ),
          AppCard(
            padding: const EdgeInsets.all(Space.sm),
            child: Column(
              children: [
                for (final (index, entry) in board.entries.indexed)
                  _EntryRow(rank: index + 1, entry: entry),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SampleNotice extends StatelessWidget {
  const _SampleNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(Space.lg),
    decoration: BoxDecoration(
      color: context.colors.yolkSoft,
      borderRadius: BorderRadius.circular(Corner.card),
    ),
    child: Row(
      spacing: Space.md,
      children: [
        Icon(Icons.info_outline_rounded, color: context.colors.text),
        Expanded(
          child: Text(
            'These classmates are samples, not real people. Your own XP is '
            'real.',
            style: context.text.bodyMedium,
          ),
        ),
      ],
    ),
  );
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.rank, required this.entry});

  final int rank;
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (medal, onMedal) = switch (rank) {
      1 => (colors.yolk, AppColors.onWarm),
      2 => (colors.accent, AppColors.onWarm),
      3 => (colors.primary, colors.onPrimary),
      _ => (Colors.transparent, colors.textMuted),
    };
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm,
        ),
        decoration: BoxDecoration(
          color: entry.isLearner ? colors.primarySoft : null,
          borderRadius: BorderRadius.circular(Corner.control),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              padding: const EdgeInsets.all(Space.xs),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: medal, shape: BoxShape.circle),
              child: FittedBox(
                child: Text(
                  '$rank',
                  style: AppType.style(
                    16,
                    FontWeight.w800,
                  ).copyWith(color: onMedal),
                ),
              ),
            ),
            const SizedBox(width: Space.md),
            if (entry.isLearner)
              const LearnerAvatar(size: 40)
            else
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: colors.muted,
                  child: Text(
                    entry.name.characters.first,
                    style: context.text.titleMedium,
                  ),
                ),
              ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Text(
                entry.isLearner ? '${entry.name} (you)' : entry.name,
                style: entry.isLearner
                    ? context.text.titleMedium
                    : context.text.bodyLarge,
              ),
            ),
            const SizedBox(width: Space.sm),
            Text('${entry.xp} XP', style: context.text.titleSmall),
          ],
        ),
      ),
    );
  }
}
