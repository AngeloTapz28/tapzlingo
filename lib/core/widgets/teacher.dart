import 'package:flutter/widgets.dart';

enum Mood { happy, worried }

/// The egg teacher from the chest up, with a face that shows a [mood].
class Teacher extends StatelessWidget {
  const Teacher({required this.width, required this.mood, super.key});

  static const picture = AssetImage('assets/brand/teacher.png');

  /// Height for each unit of width in the picture.
  static const ratio = 396 / 360;

  final double width;
  final Mood mood;

  @override
  Widget build(BuildContext context) => Image(
    image: picture,
    width: width,
    height: width * ratio,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    // No face without a head while the picture is still loading.
    frameBuilder: (_, image, frame, isReady) => isReady || frame != null
        ? CustomPaint(foregroundPainter: _FacePainter(mood), child: image)
        : image,
  );
}

/// Eyes and mouth on the yolk.
class _FacePainter extends CustomPainter {
  const _FacePainter(this.mood);

  static const _ink = Color(0xFF5B2508);

  final Mood mood;

  @override
  void paint(Canvas canvas, Size size) {
    // One unit is the radius of the yolk, measured in the picture.
    canvas
      ..translate(size.width * 0.5, size.width * 0.272)
      ..scale(size.width * 0.134);
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 0.14;
    final fill = Paint()..color = _ink;
    for (final side in const [-1.0, 1.0]) {
      if (mood == Mood.happy) {
        canvas.drawPath(
          Path()
            ..moveTo(side * 0.42 - 0.2, -0.02)
            ..quadraticBezierTo(side * 0.42, -0.42, side * 0.42 + 0.2, -0.02),
          line,
        );
      } else {
        canvas
          ..drawCircle(Offset(side * 0.4, -0.08), 0.13, fill)
          ..drawLine(
            Offset(side * 0.58, -0.32),
            Offset(side * 0.26, -0.46),
            line,
          );
      }
    }
    if (mood == Mood.happy) {
      canvas
        ..drawPath(
          Path()
            ..moveTo(-0.34, 0.2)
            ..quadraticBezierTo(0, 0.95, 0.34, 0.2)
            ..close(),
          fill,
        )
        ..drawPath(
          Path()
            ..moveTo(-0.2, 0.28)
            ..lineTo(0.2, 0.28),
          line..color = const Color(0xFFFFFFFF),
        );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(-0.22, 0.48)
          ..quadraticBezierTo(0, 0.2, 0.22, 0.48),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_FacePainter old) => old.mood != mood;
}
