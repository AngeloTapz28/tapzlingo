import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The spiral flower Japanese teachers draw on good work.
class Hanamaru extends StatelessWidget {
  const Hanamaru({
    required this.size,
    required this.color,
    this.drawn = 1,
    super.key,
  });

  /// How much of it the pen has drawn, from 0 to 1.
  final double drawn;

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _HanamaruPainter(color, drawn),
  );
}

class _HanamaruPainter extends CustomPainter {
  const _HanamaruPainter(this.color, this.drawn);

  final double drawn;

  static const _petals = 8;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    Offset at(double angle, double distance) =>
        center + Offset.fromDirection(angle, distance);

    final petalBase = radius * 0.72;
    final petals = Path()..moveTo(at(0, petalBase).dx, at(0, petalBase).dy);
    for (var i = 1; i <= _petals; i++) {
      petals.arcToPoint(
        at(i * 2 * math.pi / _petals, petalBase),
        radius: Radius.circular(radius * 0.29),
      );
    }

    // One and a half turns, opening out from the middle.
    final spiral = Path()..moveTo(center.dx, center.dy);
    const steps = 48;
    for (var i = 1; i <= steps; i++) {
      final point = at(i / steps * 3 * math.pi, radius * 0.48 * i / steps);
      spiral.lineTo(point.dx, point.dy);
    }

    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.width * 0.075
      ..color = color;
    // From the middle outwards, in one go.
    _trace(canvas, spiral, drawn * 2.4, pen);
    _trace(canvas, petals, (drawn - 1 / 2.4) * 2.4 / 1.4, pen);
  }

  @override
  bool shouldRepaint(_HanamaruPainter old) =>
      old.color != color || old.drawn != drawn;

  static void _trace(Canvas canvas, Path path, double part, Paint pen) {
    if (part <= 0) return;
    if (part >= 1) return canvas.drawPath(path, pen);
    for (final line in path.computeMetrics()) {
      canvas.drawPath(line.extractPath(0, line.length * part), pen);
    }
  }
}
