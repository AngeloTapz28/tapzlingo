import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/widgets/hanamaru.dart';
import '../../../../core/widgets/teacher.dart';
import '../../../gamification/data/drift_attendance_repository.dart';
import '../../../gamification/domain/attendance.dart';
import '../../../learn/data/drift_curriculum_repository.dart';
import '../../application/lesson_player.dart';
import 'reward_list.dart';

class CompletionView extends ConsumerWidget {
  const CompletionView({
    required this.player,
    required this.request,
    required this.onRetrySave,
    super.key,
  });

  final PlayerState player;
  final PlayRequest request;
  final VoidCallback onRetrySave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final session = player.session;
    final isPractice = request is PlayPractice;
    final saved = player.save == SaveStatus.saved;
    final failed = player.save == SaveStatus.failed;
    final streak = (ref.watch(attendanceProvider).value ?? const Attendance())
        .streakOn(ref.watch(todayProvider))
        .length;
    final next = ref.watch(courseProvider).value?.current;
    final percent = (session.accuracy * 100).round();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: session.isPerfect ? const _FullMarks() : const _Stamp(),
              ),
              const SizedBox(height: Space.lg),
              Text(
                switch ((isPractice, session.isPerfect)) {
                  (true, true) => 'Perfect practice!',
                  (true, false) => 'Practice finished!',
                  (false, true) => 'Perfect lesson!',
                  (false, false) => 'Lesson finished!',
                },
                textAlign: TextAlign.center,
                style: context.text.headlineMedium,
              ),
              if (session.isPerfect)
                Text(
                  'はなまる！',
                  textAlign: TextAlign.center,
                  semanticsLabel: 'Full marks from your teacher',
                  style: AppType.japanese(22, color: AppColors.redPen),
                ),
              const SizedBox(height: Space.xs),
              Text(
                player.title,
                textAlign: TextAlign.center,
                style: context.text.bodyLarge?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: Space.xl),
              if (failed)
                Text(
                  'Your result could not be saved. Try again before you leave, '
                  'or it will not count.',
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge,
                )
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Space.md,
                    children: [
                      _Result(
                        value: player.reward?.xp ?? 0,
                        prefix: '+',
                        label: 'XP',
                      ),
                      _Result(value: percent, suffix: '%', label: 'Correct'),
                      _Result(
                        value: streak,
                        label: streak == 1 ? 'Day streak' : 'Days streak',
                      ),
                    ],
                  ),
                ),
              if (player.reward case final reward?) ...[
                const SizedBox(height: Space.lg),
                RewardList(reward: reward),
              ],
              const SizedBox(height: Space.xl),
              if (failed)
                FilledButton(
                  onPressed: onRetrySave,
                  child: const Text('Try again'),
                )
              else if (isPractice)
                FilledButton(
                  onPressed: saved ? () => context.go('/practice') : null,
                  child: const Text('More practice'),
                )
              else if (next != null)
                FilledButton(
                  onPressed: saved
                      ? () => context.pushReplacement('/play/${next.id}')
                      : null,
                  child: const Text('Next lesson'),
                ),
              const SizedBox(height: Space.sm),
              TextButton(
                onPressed: saved || failed ? () => context.go('/home') : null,
                child: const Text('Back to home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A big flower mark, drawn around the teacher when nothing was missed.
class _FullMarks extends StatelessWidget {
  const _FullMarks();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: context.motion(Motion.reward),
    curve: Curves.easeOutBack,
    builder: (_, value, child) => Transform.rotate(
      angle: (1 - value) * -0.6,
      child: Transform.scale(scale: value, child: child),
    ),
    child: const SizedBox.square(
      dimension: 184,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Hanamaru(size: 184, color: AppColors.redPen),
          Teacher(width: 106, mood: Mood.happy),
        ],
      ),
    ),
  );
}

/// The teacher's flower stamp, pressed onto the page.
class _Stamp extends StatelessWidget {
  const _Stamp();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 208,
    child: Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Corner.hero),
          child: Image.asset(
            'assets/brand/mascot.png',
            width: 184,
            height: 184,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: context.motion(Motion.reward),
            curve: Curves.easeOutBack,
            builder: (_, value, child) => Transform.rotate(
              angle: (1 - value) * -0.6,
              child: Transform.scale(scale: value, child: child),
            ),
            child: Container(
              width: 84,
              height: 84,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.colors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.background, width: 5),
              ),
              child: const Hanamaru(size: 60, color: AppColors.onWarm),
            ),
          ),
        ),
      ],
    ),
  );
}

/// A result that counts up to its value.
class _Result extends StatelessWidget {
  const _Result({
    required this.value,
    required this.label,
    this.prefix = '',
    this.suffix = '',
  });

  final int value;
  final String label;
  final String prefix;
  final String suffix;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: context.colors.yolkSoft,
        borderRadius: BorderRadius.circular(Corner.card),
      ),
      child: MergeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: value),
              duration: context.motion(Motion.reward),
              curve: Motion.curve,
              builder: (context, shown, _) => FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$prefix$shown$suffix',
                  style: context.text.headlineMedium,
                ),
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: context.text.labelMedium,
            ),
          ],
        ),
      ),
    ),
  );
}
