import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/teacher.dart';
import '../../../audio/presentation/tap_to_hear.dart';
import '../../../gamification/domain/lesson_reward.dart';
import '../../../lesson/application/lesson_player.dart';
import '../../../lesson/presentation/widgets/reward_list.dart';
import '../../domain/speed_round.dart';

/// A centred column that scrolls on small screens.
class _Page extends StatelessWidget {
  const _Page({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(Space.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

class SpeedReadyView extends StatelessWidget {
  const SpeedReadyView({
    required this.best,
    required this.onStart,
    required this.onLeave,
    super.key,
  });

  final int best;
  final VoidCallback onStart;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => _Page(
    children: [
      const Center(child: Teacher(width: 150, mood: Mood.happy)),
      const SizedBox(height: Space.lg),
      Semantics(
        header: true,
        child: Text(
          'Speed round',
          textAlign: TextAlign.center,
          style: context.text.headlineMedium,
        ),
      ),
      const SizedBox(height: Space.sm),
      Text(
        'You have 60 seconds. Pick the right answer as often as you can. '
        'A wrong one costs a little time.',
        textAlign: TextAlign.center,
        style: context.text.bodyLarge?.copyWith(
          color: context.colors.textMuted,
        ),
      ),
      if (best > 0) ...[
        const SizedBox(height: Space.md),
        Text(
          'Your best: $best',
          textAlign: TextAlign.center,
          style: context.text.titleMedium,
        ),
      ],
      const SizedBox(height: Space.xl),
      FilledButton(
        autofocus: true,
        onPressed: onStart,
        child: const Text('Start'),
      ),
      const SizedBox(height: Space.sm),
      TextButton(onPressed: onLeave, child: const Text('Not now')),
    ],
  );
}

/// The way out, the time left and the score.
class SpeedHeader extends StatelessWidget {
  const SpeedHeader({
    required this.time,
    required this.right,
    required this.onLeave,
    super.key,
  });

  static const _hurry = 10;

  final Animation<double> time;
  final int right;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.md,
      ),
      child: Row(
        spacing: Space.md,
        children: [
          IconButton(
            tooltip: 'Leave',
            onPressed: onLeave,
            icon: const Icon(Icons.close_rounded),
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: time,
              builder: (context, _) {
                final length = SpeedDeck.roundLength.inSeconds;
                final left = (length * (1 - time.value)).ceil();
                return Row(
                  spacing: Space.md,
                  children: [
                    Expanded(
                      child: ExcludeSemantics(
                        child: LinearProgressIndicator(
                          value: 1 - time.value,
                          minHeight: 12,
                          borderRadius: BorderRadius.circular(12),
                          color: left <= _hurry
                              ? colors.accent
                              : colors.primary,
                          backgroundColor: colors.muted,
                        ),
                      ),
                    ),
                    Text(
                      '$left s',
                      semanticsLabel: '$left seconds left',
                      style: context.text.titleSmall,
                    ),
                  ],
                );
              },
            ),
          ),
          Semantics(
            label: '$right right',
            excludeSemantics: true,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.xs,
              ),
              decoration: BoxDecoration(
                color: colors.yolk,
                border: Border.all(color: colors.ink, width: 2),
                borderRadius: BorderRadius.circular(Corner.control),
              ),
              child: Row(
                spacing: Space.xs,
                children: [
                  const Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: AppColors.onWarm,
                  ),
                  Text(
                    '$right',
                    style: context.text.titleMedium?.copyWith(
                      color: AppColors.onWarm,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SpeedFinishedView extends StatelessWidget {
  const SpeedFinishedView({
    required this.result,
    required this.bestBefore,
    required this.save,
    required this.reward,
    required this.onAgain,
    required this.onRetrySave,
    required this.onLeave,
    super.key,
  });

  static const _shownMisses = 5;

  final SpeedResult result;
  final int bestBefore;
  final SaveStatus save;
  final LessonReward? reward;
  final VoidCallback onAgain;
  final VoidCallback onRetrySave;
  final VoidCallback onLeave;

  bool get _isRecord => result.right > bestBefore;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final right = result.right;
    final failed = save == SaveStatus.failed;
    final isDone = failed || save == SaveStatus.saved;
    return _Page(
      children: [
        Center(
          child: Teacher(
            width: 130,
            mood: right == 0
                ? Mood.worried
                : _isRecord
                ? Mood.thrilled
                : Mood.happy,
            prop: right == 0
                ? Prop.sweat
                : _isRecord
                ? Prop.fan
                : null,
          ),
        ),
        const SizedBox(height: Space.lg),
        Semantics(
          header: true,
          child: Text(
            _isRecord ? 'New record!' : "Time's up!",
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
        ),
        const SizedBox(height: Space.xs),
        Text(
          right == 1 ? '1 right answer' : '$right right answers',
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
        Text(
          switch (reward) {
            final reward? when _isRecord => '+${reward.xp} XP',
            final reward? => '+${reward.xp} XP   Your best: $bestBefore',
            null when right == 0 => 'Have another go. It gets easier!',
            null when failed =>
              'Your result could not be saved. Try again before you leave, '
                  'or it will not count.',
            null => ' ',
          },
          textAlign: TextAlign.center,
          style: context.text.bodyLarge?.copyWith(color: colors.textMuted),
        ),
        if (reward case final reward?) ...[
          const SizedBox(height: Space.lg),
          RewardList(reward: reward),
        ],
        if (result.missed.isNotEmpty) ...[
          const SizedBox(height: Space.lg),
          Text('Worth another look', style: context.text.titleMedium),
          const SizedBox(height: Space.sm),
          for (final item in result.missed.take(_shownMisses))
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: _Missed(item: item),
            ),
        ],
        const SizedBox(height: Space.lg),
        FilledButton(
          onPressed: !isDone
              ? null
              : failed
              ? onRetrySave
              : onAgain,
          child: Text(failed ? 'Try again' : 'Play again'),
        ),
        const SizedBox(height: Space.sm),
        TextButton(
          onPressed: isDone ? onLeave : null,
          child: const Text('Back to practice'),
        ),
      ],
    );
  }
}

class _Missed extends StatelessWidget {
  const _Missed({required this.item});

  final SpeedItem item;

  @override
  Widget build(BuildContext context) => HearableTile(
    japanese: item.speech,
    label: '${item.japanese}, ${item.meaning}',
    color: context.colors.surface,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: Space.md,
        children: [
          Flexible(
            child: Text(
              item.japanese,
              style: AppType.japanese(20, color: context.colors.text),
            ),
          ),
          Flexible(
            child: Text(
              item.meaning,
              textAlign: TextAlign.end,
              style: context.text.bodyLarge,
            ),
          ),
        ],
      ),
    ),
  );
}
