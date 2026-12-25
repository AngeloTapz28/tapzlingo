import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/comic.dart';
import '../../../../core/widgets/hanamaru.dart';
import '../../../../core/widgets/teacher.dart';
import '../../../audio/presentation/speak_button.dart';
import '../../domain/exercise.dart';
import 'teacher_reaction.dart';

/// The main button, joined by the verdict once an answer is checked.
class LessonFooter extends StatelessWidget {
  const LessonFooter({
    required this.label,
    required this.onPressed,
    this.grade,
    this.spoken,
    this.flowerFor,
    super.key,
  });

  /// Null hides the button, for exercises that finish by themselves.
  final String? label;
  final VoidCallback? onPressed;
  final Grade? grade;

  /// Japanese that can be heard along with the verdict.
  final String? spoken;

  /// How many right answers in a row have just earned a flower mark.
  final int? flowerFor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final grade = this.grade;
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        // Long explanations scroll instead of pushing the question away.
        maxHeight: MediaQuery.sizeOf(context).height * 0.5,
      ),
      foregroundDecoration: grade == null ? null : _edge(colors),
      decoration: grade == null
          ? null
          : BoxDecoration(
              color: grade.isCorrect ? colors.primarySoft : colors.accentSoft,
              borderRadius: _corners,
            ),
      child: CustomPaint(
        painter: grade == null ? null : _DotPainter(colors.surface),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (grade != null) ...[
                      Flexible(
                        child: SingleChildScrollView(
                          child: _Verdict(grade, spoken, flowerFor),
                        ),
                      ),
                      const SizedBox(height: Space.md),
                    ],
                    if (label != null)
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.yolk,
                          foregroundColor: AppColors.onWarm,
                        ),
                        onPressed: onPressed,
                        child: Text(label!),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _corners = BorderRadius.vertical(top: Radius.circular(24));

  /// The pen line along the top. The other sides are off the screen.
  static ShapeDecoration _edge(AppColors colors) => ShapeDecoration(
    shape: _TopEdge(BorderSide(color: colors.ink, width: Comic.line)),
  );
}

class _Verdict extends StatelessWidget {
  const _Verdict(this.grade, this.spoken, this.flowerFor);

  final Grade grade;
  final String? spoken;
  final int? flowerFor;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (TeacherPlace.of(context) == TeacherPlace.bar)
              TeacherFace(mood: grade.isCorrect ? Mood.happy : Mood.worried)
            else
              Icon(
                grade.isCorrect
                    ? Icons.check_circle_rounded
                    : Icons.lightbulb_rounded,
                color: context.colors.text,
              ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(
                grade.isCorrect ? 'Correct!' : grade.missTitle,
                style: context.text.titleLarge,
              ),
            ),
            if (spoken != null) SpeakButton(japanese: spoken!),
          ],
        ),
        if (flowerFor != null) ...[
          const SizedBox(height: Space.xs),
          Row(
            spacing: Space.sm,
            children: [
              const Hanamaru(size: 24, color: AppColors.redPen),
              Expanded(
                child: Text(
                  '$flowerFor in a row!',
                  style: context.text.titleMedium,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: Space.xs),
        Text(grade.solution, style: context.text.titleMedium),
        if (grade.explanation case final explanation?)
          Text(explanation, style: context.text.bodyMedium),
      ],
    ),
  );
}

/// The printed dots of a comic, over the coloured bar.
class _DotPainter extends CustomPainter {
  const _DotPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.45);
    const gap = 12.0;
    // They get smaller away from the corner.
    for (var y = gap; y < size.height; y += gap) {
      for (var x = gap; x < size.width; x += gap) {
        final fade = 1 - (x / size.width + y / size.height) / 1.2;
        if (fade > 0) canvas.drawCircle(Offset(x, y), 2.6 * fade, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) => old.color != color;
}

/// A line that follows the rounded top corners.
class _TopEdge extends ShapeBorder {
  const _TopEdge(this.side);

  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    const radius = Radius.circular(24);
    final top = rect.top + side.width / 2;
    canvas.drawPath(
      Path()
        ..moveTo(rect.left, top + radius.y)
        ..arcToPoint(Offset(rect.left + radius.x, top), radius: radius)
        ..lineTo(rect.right - radius.x, top)
        ..arcToPoint(Offset(rect.right, top + radius.y), radius: radius),
      side.toPaint(),
    );
  }

  @override
  ShapeBorder scale(double t) => _TopEdge(side.scale(t));
}
