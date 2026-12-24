import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../domain/stroke.dart';

/// Draws strokes in a square, each up to a given share of its length.
class StrokePainter extends CustomPainter {
  const StrokePainter({
    required this.layers,
    this.guide,
    this.numbers,
    this.width = 0.062,
  });

  /// Drawn in order: strokes, their colour, and how much of each to show.
  final List<(List<Stroke>, Color, double)> layers;

  /// The dashed cross that helps with placing strokes.
  final Color? guide;

  /// Styles a small number at the start of each stroke of the last layer.
  final TextStyle? numbers;

  /// Line width as a share of the square.
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / Stroke.size;
    if (guide case final color?) {
      final pen = Paint()
        ..color = color
        ..strokeWidth = 1;
      for (var at = 0.0; at < size.width; at += 10) {
        canvas
          ..drawLine(
            Offset(at, size.height / 2),
            Offset(at + 5, size.height / 2),
            pen,
          )
          ..drawLine(
            Offset(size.width / 2, at),
            Offset(size.width / 2, at + 5),
            pen,
          );
      }
    }
    for (final (strokes, color, share) in layers) {
      final pen = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final (index, stroke) in strokes.indexed) {
        final part = (share * strokes.length - index).clamp(0.0, 1.0);
        final count = (stroke.points.length * part).ceil();
        if (count == 0) continue;
        final path = Path();
        for (final (i, point) in stroke.points.take(count).indexed) {
          final at = Offset(point.x, point.y) * scale;
          i == 0 ? path.moveTo(at.dx, at.dy) : path.lineTo(at.dx, at.dy);
        }
        canvas.drawPath(path, pen);
      }
    }
    if (numbers case final style?) {
      for (final (index, stroke) in layers.last.$1.indexed) {
        final label = TextPainter(
          text: TextSpan(text: '${index + 1}', style: style),
          textDirection: TextDirection.ltr,
        )..layout();
        // Behind where the stroke sets off, so that two strokes starting at
        // one corner, as in 日, keep their numbers apart.
        final start = stroke.points.first;
        final ahead = stroke.points[math.min(3, stroke.points.length - 1)];
        final way = Offset(ahead.x - start.x, ahead.y - start.y);
        final back = way.distance == 0 ? Offset.zero : way / way.distance * 9;
        final at =
            Offset(start.x, start.y) * scale -
            back -
            Offset(label.width / 2, label.height / 2);
        label
          ..paint(
            canvas,
            Offset(
              at.dx.clamp(0, size.width - label.width),
              at.dy.clamp(0, size.height - label.height),
            ),
          )
          ..dispose();
      }
    }
  }

  @override
  bool shouldRepaint(StrokePainter old) => true;
}
