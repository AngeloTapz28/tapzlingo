import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../domain/course.dart';
import '../widgets/lesson_symbol.dart';

/// A lesson on the path: a thick round button that can be pushed down.
class LessonDisc extends StatefulWidget {
  const LessonDisc({
    required this.lesson,
    required this.isCurrent,
    required this.accent,
    required this.time,
    required this.onTap,
    super.key,
  });

  static const size = 74.0;
  static const _depth = 8.0;

  final Lesson lesson;
  final bool isCurrent;

  /// The colour once the lesson is finished.
  final Color accent;
  final Animation<double> time;
  final VoidCallback onTap;

  @override
  State<LessonDisc> createState() => _LessonDiscState();
}

class _LessonDiscState extends State<LessonDisc> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lesson = widget.lesson;
    final (fill, onFill) = lesson.isComplete
        ? (widget.accent, Colors.white)
        : widget.isCurrent
        ? (colors.yolk, AppColors.onWarm)
        : (colors.muted, colors.textMuted);
    final status = lesson.isComplete
        ? 'completed'
        : widget.isCurrent
        ? 'next lesson'
        : 'not started';
    final sink = _isPressed ? LessonDisc._depth : 0.0;
    return Semantics(
      button: true,
      label: 'Lesson ${lesson.number}, ${lesson.title}, $status',
      child: SizedBox.square(
        dimension: LessonDisc.size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (widget.isCurrent && !lesson.isComplete)
              Positioned.fill(
                child: CustomPaint(painter: _RingPainter(widget.time)),
              ),
            // The side of the button, which stays where it is.
            Positioned.fill(
              top: LessonDisc._depth,
              bottom: -LessonDisc._depth,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.ink,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            AnimatedPositioned(
              duration: context.motion(Motion.press),
              left: 0,
              right: 0,
              top: sink,
              height: LessonDisc.size,
              child: Stack(
                clipBehavior: Clip.none,
                fit: StackFit.expand,
                children: [
                  Material(
                    color: fill,
                    shape: CircleBorder(
                      side: BorderSide(color: colors.ink, width: 3),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: widget.onTap,
                      onHighlightChanged: (isPressed) =>
                          setState(() => _isPressed = isPressed),
                      child: Center(
                        child: LessonSymbol(
                          lesson: lesson,
                          size: 32,
                          color: onFill,
                        ),
                      ),
                    ),
                  ),
                  if (lesson.isComplete)
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.ink, width: 2.5),
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: colors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A ring that spreads from the lesson to do next.
class _RingPainter extends CustomPainter {
  const _RingPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    // Thirty times a loop, so every two seconds. A still ring at rest.
    final p = time.value == 0 ? 0.35 : (time.value * 30) % 1;
    canvas.drawCircle(
      size.center(const Offset(0, 4)),
      size.width / 2 + 2 + 18 * p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = Colors.white.withValues(alpha: 0.95 * (1 - p)),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.time != time;
}
