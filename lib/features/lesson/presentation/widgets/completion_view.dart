import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/widgets/comic.dart';
import '../../../../core/widgets/hanamaru.dart';
import '../../../../core/widgets/teacher.dart';
import '../../../gamification/data/drift_attendance_repository.dart';
import '../../../gamification/domain/attendance.dart';
import '../../../learn/data/drift_curriculum_repository.dart';
import '../../../learn/domain/course.dart';
import '../../../learn/presentation/places/while_visible.dart';
import '../../../learn/presentation/stamps/travel_book_page.dart';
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

  /// The unit this lesson was the last one of, if it was.
  CourseUnit? _newStamp(WidgetRef ref) {
    final request = this.request;
    if (request is! PlayLesson || (player.reward?.isRepeat ?? true)) {
      return null;
    }
    for (final unit
        in ref.watch(courseProvider).value?.units ?? <CourseUnit>[]) {
      if (unit.isComplete &&
          unit.lessons.any((lesson) => lesson.id == request.id)) {
        return unit;
      }
    }
    return null;
  }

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

    return _Rays(
      confetti: session.isPerfect,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: _FadingEnd(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(Space.xl),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: session.isPerfect
                                ? const _FullMarks()
                                : const _Stamp(),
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
                            style: context.text.headlineMedium?.copyWith(
                              fontSize: 32,
                              shadows: Comic.outline(colors.surface, 4),
                            ),
                          ),
                          if (session.isPerfect)
                            Text(
                              'はなまる！',
                              textAlign: TextAlign.center,
                              semanticsLabel: 'Full marks from your teacher',
                              style: AppType.japanese(
                                24,
                                color: AppColors.redPen,
                              ).copyWith(shadows: Comic.outline(Colors.white)),
                            ),
                          const SizedBox(height: Space.xs),
                          Text(
                            player.title,
                            textAlign: TextAlign.center,
                            style: context.text.titleMedium,
                          ),
                          const SizedBox(height: Space.lg),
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
                                    index: 0,
                                    value: player.reward?.xp ?? 0,
                                    prefix: '+',
                                    label: 'XP',
                                  ),
                                  _Result(
                                    index: 1,
                                    value: percent,
                                    suffix: '%',
                                    label: 'Correct',
                                  ),
                                  _Result(
                                    index: 2,
                                    value: streak,
                                    label: streak == 1
                                        ? 'Day streak'
                                        : 'Days streak',
                                  ),
                                ],
                              ),
                            ),
                          if (_newStamp(ref) case final unit?) ...[
                            const SizedBox(height: Space.lg),
                            NewStampCard(unit: unit),
                          ],
                          if (player.reward case final reward?) ...[
                            const SizedBox(height: Space.lg),
                            RewardList(reward: reward),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Always in sight, however long the list of rewards is.
            Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.xl,
                    Space.sm,
                    Space.xl,
                    Space.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (failed)
                        FilledButton(
                          onPressed: onRetrySave,
                          child: const Text('Try again'),
                        )
                      else if (isPractice)
                        FilledButton(
                          onPressed: saved
                              ? () => context.go('/practice')
                              : null,
                          child: const Text('More practice'),
                        )
                      else if (next != null)
                        FilledButton(
                          onPressed: saved
                              ? () =>
                                    context.pushReplacement('/play/${next.id}')
                              : null,
                          child: const Text('Next lesson'),
                        ),
                      const SizedBox(height: Space.sm),
                      TextButton(
                        onPressed: saved || failed
                            ? () => context.go('/home')
                            : null,
                        child: const Text('Back to home'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lets a long list of rewards fade out above the buttons.
class _FadingEnd extends StatelessWidget {
  const _FadingEnd({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (bounds) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0, 1 - Space.xl / math.max(bounds.height, Space.xl), 1],
      colors: const [Colors.white, Colors.white, Colors.transparent],
    ).createShader(bounds),
    child: child,
  );
}

/// A big flower mark, drawn around the teacher when nothing was missed.
class _FullMarks extends StatelessWidget {
  const _FullMarks();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: context.motion(Motion.reward * 2),
    builder: (_, value, _) => SizedBox.square(
      dimension: 208,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // White paper, so that the red pen shows up.
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.ink, width: Comic.line),
              boxShadow: [
                BoxShadow(
                  color: context.colors.ink,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
          ),
          Hanamaru(
            size: 186,
            color: AppColors.redPen,
            drawn: Curves.easeInOut.transform(value),
          ),
          Transform.scale(
            scale: const Interval(
              0.5,
              1,
              curve: Curves.easeOutBack,
            ).transform(value),
            child: const Teacher(width: 106, mood: Mood.thrilled),
          ),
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
    required this.index,
    required this.value,
    required this.label,
    this.prefix = '',
    this.suffix = '',
  });

  /// Later ones arrive later.
  final int index;
  final int value;
  final String label;
  final String prefix;
  final String suffix;

  @override
  Widget build(BuildContext context) => Expanded(
    child: _Pop(
      index: index,
      child: Container(
        padding: const EdgeInsets.all(Space.md),
        decoration: comicBox(context),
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
    ),
  );
}

/// Arrives with a jump.
class _Pop extends StatelessWidget {
  const _Pop({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: context.motion(Motion.reward + Motion.transition * index),
    curve: Interval(index / (index + 2), 1, curve: Curves.easeOutBack),
    builder: (_, value, child) => Transform.scale(scale: value, child: child),
    child: child,
  );
}

/// Warm light turning slowly behind the results.
class _Rays extends StatelessWidget {
  const _Rays({required this.confetti, required this.child});

  final bool confetti;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isNight = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: WhileVisible(
            loop: const Duration(seconds: 60),
            builder: (_, time) => CustomPaint(
              size: Size.infinite,
              painter: _RayPainter(time, isNight: isNight),
            ),
          ),
        ),
        child,
        if (confetti) const Confetti(count: 60),
      ],
    );
  }
}

class _RayPainter extends CustomPainter {
  const _RayPainter(this.time, {required this.isNight}) : super(repaint: time);

  final Animation<double> time;
  final bool isNight;

  static const _rays = 20;

  @override
  void paint(Canvas canvas, Size size) {
    final page = Offset.zero & size;
    canvas
      ..clipRect(page)
      ..drawRect(
        page,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isNight
                ? const [
                    Color(0xFF3A3115),
                    Color(0xFF3B2616),
                    Color(0xFF3A1F2B),
                  ]
                : const [
                    Color(0xFFFFE9AE),
                    Color(0xFFFFDDB8),
                    Color(0xFFFFCFD8),
                  ],
          ).createShader(page),
      )
      ..translate(size.width / 2, math.min(size.height * 0.3, 240))
      // The rays look the same after one step, so a loop has no jump.
      ..rotate(time.value * 4 * 2 * math.pi / _rays);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: isNight ? 0.045 : 0.4);
    final reach = size.longestSide * 1.2;
    const half = math.pi / _rays / 2;
    for (var i = 0; i < _rays; i++) {
      final middle = i * 2 * math.pi / _rays;
      final a = Offset.fromDirection(middle - half, reach);
      final b = Offset.fromDirection(middle + half, reach);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RayPainter old) =>
      old.time != time || old.isNight != isNight;
}
