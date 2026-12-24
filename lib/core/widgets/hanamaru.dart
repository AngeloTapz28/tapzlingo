import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The spiral flower Japanese teachers draw on good work.
class Hanamaru extends StatelessWidget {
  const Hanamaru({required this.size, required this.color, super.key});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _HanamaruPainter(color));
}

class _HanamaruPainter extends CustomPainter {
  const _HanamaruPainter(this.color);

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
    canvas
      ..drawPath(petals, pen)
      ..drawPath(spiral, pen);
  }

  @override
  bool shouldRepaint(_HanamaruPainter old) => old.color != color;
}
