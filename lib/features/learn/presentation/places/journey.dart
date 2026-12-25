import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/comic.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../../core/widgets/teacher.dart';
import '../../domain/course.dart';
import '../stamps/unit_stamp.dart';
import 'lesson_disc.dart';
import 'place.dart';
import 'place_painter.dart';
import 'while_visible.dart';

/// One unit: a place in Japan with its lessons along a path.
class Journey extends StatelessWidget {
  const Journey({
    required this.unit,
    required this.currentId,
    required this.onOpen,
    this.currentKey,
    super.key,
  });

  /// Finds the current lesson, if it is in this unit.
  final Key? currentKey;

  final CourseUnit unit;

  /// The lesson the learner has reached, which may be in another unit.
  final String? currentId;
  final ValueChanged<Lesson> onOpen;

  static const _rowHeight = 112.0;

  @override
  Widget build(BuildContext context) {
    final scenery = sceneryOf(unit.id, unit.number);
    final isNight = Theme.of(context).brightness == Brightness.dark;
    final rows = unit.lessons.length;
    return LayoutBuilder(
      builder: (context, constraints) => WhileVisible(
        loop: PlaceMotionPainter.loop,
        builder: (context, time) => CustomPaint(
          painter: PlacePainter(
            scenery: scenery,
            isNight: isNight,
            rows: rows,
            rowHeight: _rowHeight,
          ),
          // Its own layer, so that the place behind it is drawn only once.
          child: RepaintBoundary(
            child: CustomPaint(
              painter: PlaceMotionPainter(
                scenery: scenery,
                isNight: isNight,
                time: time,
              ),
              child: RepaintBoundary(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Space.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: PlaceFrame(constraints.maxWidth).horizon,
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          heightFactor: 1,
                          child: _Plate(
                            unit: unit,
                            color: scenery.place.accent,
                          ),
                        ),
                      ),
                      _Path(
                        lessons: unit.lessons,
                        currentId: currentId,
                        currentKey: currentKey,
                        width: constraints.maxWidth,
                        accent: scenery.place.accent,
                        time: time,
                        onOpen: onOpen,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The name of the unit and how far the learner is.
class _Plate extends StatelessWidget {
  const _Plate({required this.unit, required this.color});

  final CourseUnit unit;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Space.md),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(Space.lg, 10, Space.lg, Space.md),
      decoration: comicBox(context, radius: Corner.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Unit ${unit.number}: ${unit.title}',
                    style: context.text.titleLarge,
                  ),
                ),
              ),
              // On paper, as its ink is too dark for the night.
              if (unit.isComplete)
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: stampPaper,
                    shape: BoxShape.circle,
                  ),
                  child: UnitStamp(unit: unit, size: 44),
                ),
            ],
          ),
          Text(
            unit.subtitle,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          const SizedBox(height: Space.sm),
          ProgressBar(
            value: unit.completed / unit.lessons.length,
            label:
                '${unit.completed} of ${unit.lessons.length} '
                'lessons finished in unit ${unit.number}',
            color: color,
          ),
        ],
      ),
    ),
  );
}

class _Path extends StatelessWidget {
  const _Path({
    required this.lessons,
    required this.currentId,
    required this.currentKey,
    required this.width,
    required this.accent,
    required this.time,
    required this.onOpen,
  });

  final List<Lesson> lessons;
  final String? currentId;
  final Key? currentKey;
  final double width;
  final Color accent;
  final Animation<double> time;
  final ValueChanged<Lesson> onOpen;

  static const _gap = 10.0;

  Offset _center(int row) {
    final sway = math.min(width * 0.23, 130.0);
    return Offset(
      width / 2 + (row.isEven ? -sway : sway),
      Journey._rowHeight * (row + 0.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reached = lessons.indexWhere((lesson) => !lesson.isComplete);
    return SizedBox(
      height: Journey._rowHeight * lessons.length,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            size: Size.infinite,
            painter: _TrailPainter(
              stops: [for (var i = 0; i < lessons.length; i++) _center(i)],
              reached: reached < 0 ? lessons.length - 1 : reached,
              ground: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF968D76)
                  : const Color(0xFFFFFAF0),
              walked: colors.accent,
              ahead: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF5B5444)
                  : const Color(0xFFB9AF9A),
            ),
          ),
          for (final (row, lesson) in lessons.indexed)
            ..._stop(context, row, lesson),
        ],
      ),
    );
  }

  List<Widget> _stop(BuildContext context, int row, Lesson lesson) {
    final center = _center(row);
    final isLeft = row.isEven;
    final isCurrent = lesson.id == currentId;
    const half = LessonDisc.size / 2;
    // From the edge of the page to the button.
    final outside = (isLeft ? center.dx : width - center.dx) - half;
    final teacherWidth = math.min(outside + 12, 92.0);
    return [
      // Names sit on the roomy side, opposite the lesson.
      Positioned(
        top: center.dy - 48,
        height: 96,
        left: isLeft ? center.dx + half + _gap : Space.sm,
        right: isLeft ? Space.sm : width - center.dx + half + _gap,
        child: ExcludeSemantics(
          child: Align(
            alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
            child: _Name(
              title: lesson.title,
              isCurrent: isCurrent,
              onTap: () => onOpen(lesson),
            ),
          ),
        ),
      ),
      Positioned(
        left: center.dx - half,
        top: center.dy - half,
        child: LessonDisc(
          key: isCurrent ? currentKey : null,
          lesson: lesson,
          isCurrent: isCurrent,
          accent: accent,
          time: time,
          onTap: () => onOpen(lesson),
        ),
      ),
      if (isCurrent)
        Positioned(
          left: isLeft ? center.dx - half + 6 - teacherWidth : null,
          right: isLeft ? null : width - center.dx - half + 6 - teacherWidth,
          top: center.dy + 40 - teacherWidth * Teacher.ratio,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: time,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, 3 * math.sin(time.value * 40 * math.pi)),
                child: child,
              ),
              child: Teacher(width: teacherWidth, mood: Mood.happy),
            ),
          ),
        ),
    ];
  }
}

class _Name extends StatelessWidget {
  const _Name({
    required this.title,
    required this.isCurrent,
    required this.onTap,
  });

  final String title;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.xs + 2,
      ),
      decoration: comicBox(context, radius: Corner.control + 2, depth: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isCurrent)
            Text(
              'Start here',
              style: context.text.labelMedium?.copyWith(
                color: context.colors.primary,
              ),
            ),
          Flexible(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
          ),
        ],
      ),
    ),
  );
}

/// A white road with a dotted line, coloured as far as the learner has come.
class _TrailPainter extends CustomPainter {
  _TrailPainter({
    required this.stops,
    required this.reached,
    required this.ground,
    required this.walked,
    required this.ahead,
  });

  final List<Offset> stops;
  final int reached;
  final Color ground;
  final Color walked;
  final Color ahead;

  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final legs = [
      for (var i = 1; i < stops.length; i++)
        Path()
          ..moveTo(stops[i - 1].dx, stops[i - 1].dy)
          ..cubicTo(
            stops[i - 1].dx,
            (stops[i - 1].dy + stops[i].dy) / 2 + 6,
            stops[i].dx,
            (stops[i - 1].dy + stops[i].dy) / 2 - 6,
            stops[i].dx,
            stops[i].dy,
          ),
    ];
    for (final leg in legs) {
      canvas.drawPath(
        leg.shift(const Offset(0, 6)),
        road
          ..strokeWidth = 24
          ..color = const Color(0x22000000),
      );
    }
    for (final (i, leg) in legs.indexed) {
      canvas.drawPath(
        leg,
        road
          ..strokeWidth = 22
          ..color = ground,
      );
      final dots = Paint()..color = i < reached ? walked : ahead;
      for (final part in leg.computeMetrics()) {
        for (var at = 9.0; at < part.length; at += 17) {
          canvas.drawCircle(part.getTangentForOffset(at)!.position, 3.6, dots);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_TrailPainter old) =>
      old.reached != reached ||
      old.stops.length != stops.length ||
      old.stops.first != stops.first ||
      old.ground != ground ||
      old.walked != walked ||
      old.ahead != ahead;
}
