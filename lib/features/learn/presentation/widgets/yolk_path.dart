import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/brand.dart';
import '../../domain/course.dart';
import 'lesson_symbol.dart';

/// The Tapzlingo learning path: lessons joined by a trail of egg yolk that
/// runs as far as the lesson the learner has reached.
class YolkPath extends StatelessWidget {
  const YolkPath({
    required this.lessons,
    required this.currentId,
    required this.onOpen,
    this.axis = Axis.horizontal,
    super.key,
  });

  final List<Lesson> lessons;
  final String? currentId;
  final ValueChanged<Lesson> onOpen;
  final Axis axis;

  static const _stopSize = 72.0;
  static const _rowHeight = 124.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => axis == Axis.horizontal
        ? _horizontal(context, constraints.maxWidth)
        : _vertical(context, constraints.maxWidth),
  );

  int get _reached {
    final index = lessons.indexWhere((lesson) => !lesson.isComplete);
    return index < 0 ? lessons.length : index;
  }

  Widget _trail(
    BuildContext context,
    List<Offset> centers,
    Size size,
    Offset start,
    Offset end,
  ) {
    final colors = context.colors;
    final started = _reached > 0 || lessons.any((l) => l.id == currentId);
    return CustomPaint(
      size: size,
      painter: _TrailPainter(
        points: [start, ...centers, end],
        // Point 0 is the loose end, so lesson n sits at point n + 1.
        reached: started ? _reached + 1 : 0,
        axis: axis,
        base: colors.muted,
        baseLine: colors.line,
        yolk: colors.yolk,
        yolkEdge: colors.accent,
      ),
    );
  }

  Widget _horizontal(BuildContext context, double width) {
    final slot = width / lessons.length;
    final centers = [
      for (var i = 0; i < lessons.length; i++)
        Offset(slot * (i + 0.5), i.isEven ? 52 : 88),
    ];
    return Column(
      children: [
        SizedBox(
          height: 136,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _trail(
                context,
                centers,
                Size(width, 136),
                const Offset(-24, 84),
                Offset(width + 24, lessons.length.isEven ? 56 : 84),
              ),
              for (final (i, lesson) in lessons.indexed)
                _positioned(centers[i], lesson),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final lesson in lessons)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.xs),
                  child: ExcludeSemantics(
                    child: Text(
                      lesson.title,
                      textAlign: TextAlign.center,
                      style: context.text.labelMedium?.copyWith(
                        color: lesson.id == currentId
                            ? context.colors.text
                            : context.colors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _vertical(BuildContext context, double width) {
    final middle = width / 2;
    final sway = math.min(width * 0.28, 150.0);
    final centers = [
      for (var i = 0; i < lessons.length; i++)
        Offset(middle + (i.isEven ? -sway : sway), _rowHeight * (i + 0.5)),
    ];
    final height = _rowHeight * lessons.length;
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _trail(
            context,
            centers,
            Size(width, height),
            centers.first,
            centers.last,
          ),
          for (final (i, lesson) in lessons.indexed) ...[
            _positioned(centers[i], lesson),
            // Labels sit on the roomy side, opposite the lesson.
            Positioned(
              top: centers[i].dy - 34,
              height: 68,
              left: i.isEven ? centers[i].dx + _stopSize / 2 + Space.lg : 0,
              right: i.isEven
                  ? 0
                  : width - centers[i].dx + _stopSize / 2 + Space.lg,
              child: ExcludeSemantics(
                child: Align(
                  alignment: i.isEven
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(Corner.control),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.sm,
                        vertical: Space.xs,
                      ),
                      child: Text(
                        lesson.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: i.isEven ? TextAlign.left : TextAlign.right,
                        style: context.text.titleMedium,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _positioned(Offset center, Lesson lesson) => Positioned(
    left: center.dx - _stopSize / 2,
    top: center.dy - _stopSize / 2,
    child: _LessonStop(
      lesson: lesson,
      isCurrent: lesson.id == currentId,
      onTap: () => onOpen(lesson),
    ),
  );
}

class _LessonStop extends StatelessWidget {
  const _LessonStop({
    required this.lesson,
    required this.isCurrent,
    required this.onTap,
  });

  final Lesson lesson;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (rim, fill, ink) = lesson.isComplete
        ? (colors.primary, colors.primarySoft, colors.text)
        : isCurrent
        ? (colors.accent, colors.yolk, AppColors.onWarm)
        : (colors.line, colors.muted, colors.textMuted);
    final status = lesson.isComplete
        ? 'completed'
        : isCurrent
        ? 'next lesson'
        : 'not started';
    return Semantics(
      button: true,
      label: 'Lesson ${lesson.number}, ${lesson.title}, $status',
      child: SizedBox.square(
        dimension: YolkPath._stopSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: colors.surface,
              shape: CircleBorder(side: BorderSide(color: rim, width: 4)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Center(
                  child: Ink(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: fill,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: LessonSymbol(lesson: lesson, size: 26, color: ink),
                    ),
                  ),
                ),
              ),
            ),
            if (lesson.isComplete)
              Positioned(
                right: -2,
                bottom: -2,
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: colors.primary,
                  child: Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: colors.onPrimary,
                  ),
                ),
              )
            else if (isCurrent)
              const Positioned(
                right: -8,
                top: -12,
                child: IgnorePointer(child: MascotFace(size: 34)),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  _TrailPainter({
    required this.points,
    required this.reached,
    required this.axis,
    required this.base,
    required this.baseLine,
    required this.yolk,
    required this.yolkEdge,
  });

  final List<Offset> points;
  final int reached;
  final Axis axis;
  final Color base;
  final Color baseLine;
  final Color yolk;
  final Color yolkEdge;

  Path _curve(int lastPoint) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i <= lastPoint; i++) {
      final a = points[i - 1];
      final b = points[i];
      if (axis == Axis.horizontal) {
        final mid = (a.dx + b.dx) / 2;
        path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
      } else {
        final mid = (a.dy + b.dy) / 2;
        path.cubicTo(a.dx, mid, b.dx, mid, b.dx, b.dy);
      }
    }
    return path;
  }

  /// The edge first, then a slightly narrower fill on top of it.
  void _draw(Canvas canvas, Path path, Color fill, Color line) {
    void stroke(double width, Color color) => canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width
        ..color = color,
    );
    stroke(18, line);
    stroke(14, fill);
  }

  @override
  void paint(Canvas canvas, Size size) {
    _draw(canvas, _curve(points.length - 1), base, baseLine);
    if (reached > 0) _draw(canvas, _curve(reached), yolk, yolkEdge);
  }

  @override
  bool shouldRepaint(_TrailPainter old) =>
      old.reached != reached ||
      old.points.length != points.length ||
      old.points.last != points.last ||
      old.base != base ||
      old.yolk != yolk;
}
