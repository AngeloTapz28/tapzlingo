import 'package:flutter/widgets.dart';

import '../design/ink_drawing.dart';

enum Mood {
  happy,
  thrilled,
  laughing,
  wink,
  worried,
  surprised,
  thinking,
  sleepy,
}

/// Something the teacher holds up, or that floats beside the head.
enum Prop {
  thumb('''
o 3b3f46 M20 80H70V112H20Z
o ffffff M18 68H72V82H18Z
o ffe3c2 M24 68V38H33Q44 28 42 9Q55 4 57 21L54 36H75Q84 41 79 49Q83 57 76 61Q74 69 64 69H30Q24 69 24 66Z
l 2.5 d99a6c M58 48H76M58 58H75'''),
  fan('''
i 4 8a5a34 M50 78V108
o fffaf0 M50 88L4 40Q50 -8 96 40Z
f e2473f C 50 42 15
l 2 d8c9a8 M50 86L22 26M50 86L78 26M50 86L36 18M50 86L64 18'''),
  bulb('''
l 4 ffb52e M50 -4V6M12 14L19 21M88 14L81 21M0 48H9M100 48H91
o ffd93b M50 14Q78 16 78 44Q78 60 64 72V82H36V72Q22 60 22 44Q22 16 50 14Z
o b9c4c9 M37 82H63V96H37Z
l 4 99ffffff M34 44Q35 30 46 27'''),
  tea('''
l 4 c3ccc6 M38 28q-6-8 0-17M54 28q-6-8 0-17
o 4f8f86 M18 38H74V74Q74 96 56 96H36Q18 96 18 74Z
f 9cc45a E 46 40 24 5
l 4 bfe3dc M20 64q6-7 13 0t13 0t13 0t13 0'''),
  question('''
i 9 ffd93b M28 34Q28 10 52 10Q76 12 74 34Q72 48 54 54V68
o ffd93b C 54 88 7'''),
  sweat('''
o 8fd3ea M46 12Q70 44 70 60Q68 82 46 82Q24 82 22 60Q22 44 46 12Z
l 5 ffffff M34 60Q35 70 44 72''');

  const Prop(this._drawing);

  /// On a sheet of about 100 by 110.
  final String _drawing;
}

/// The egg teacher from the chest up, with a face that shows a [mood].
class Teacher extends StatelessWidget {
  const Teacher({
    required this.width,
    required this.mood,
    this.prop,
    super.key,
  });

  static const picture = AssetImage('assets/brand/teacher.png');

  /// Height for each unit of width in the picture.
  static const ratio = 396 / 360;

  final double width;
  final Mood mood;
  final Prop? prop;

  @override
  Widget build(BuildContext context) => Image(
    image: picture,
    width: width,
    height: width * ratio,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    // No face without a head while the picture is still loading.
    frameBuilder: (_, image, frame, isReady) => isReady || frame != null
        ? CustomPaint(foregroundPainter: _FacePainter(mood, prop), child: image)
        : image,
  );
}

/// Eyes and mouth on the yolk.
class _FacePainter extends CustomPainter {
  const _FacePainter(this.mood, this.prop);

  static const _ink = Color(0xFF5B2508);
  static const _red = Color(0xFFE2473F);

  final Mood mood;
  final Prop? prop;

  @override
  void paint(Canvas canvas, Size size) {
    if (prop case final prop?) {
      // Things in the hand are low, thoughts are beside the head.
      final (x, y, scale) = switch (prop) {
        Prop.thumb => (0.67, 0.55, 0.0033),
        Prop.fan => (0.68, 0.5, 0.0031),
        Prop.tea => (0.7, 0.6, 0.0029),
        Prop.bulb => (0.76, 0.02, 0.0023),
        Prop.question => (0.76, 0.0, 0.0024),
        Prop.sweat => (0.7, 0.03, 0.002),
      };
      canvas
        ..save()
        ..translate(size.width * x, size.width * y)
        ..scale(size.width * scale);
      drawInk(canvas, prop._drawing);
      canvas.restore();
    }
    // One unit is the radius of the yolk, measured in the picture.
    canvas
      ..save()
      ..translate(size.width * 0.5, size.width * 0.272)
      ..scale(size.width * 0.134);
    _eyes(canvas);
    _mouth(canvas);
    canvas.restore();
  }

  static Paint get _line => Paint()
    ..color = _ink
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 0.14;

  static Paint get _fill => Paint()..color = _ink;

  void _eyes(Canvas canvas) {
    void arc(double side, {double height = -0.4}) => canvas.drawPath(
      Path()
        ..moveTo(side * 0.42 - 0.2, -0.02)
        ..quadraticBezierTo(
          side * 0.42,
          -0.02 + height,
          side * 0.42 + 0.2,
          -0.02,
        ),
      _line,
    );
    void dot(double side, {double radius = 0.13, double x = 0, double y = 0}) =>
        canvas.drawCircle(Offset(side * 0.4 + x, -0.08 + y), radius, _fill);
    for (final side in const [-1.0, 1.0]) {
      switch (mood) {
        case Mood.happy:
          arc(side);
        case Mood.wink:
          side < 0 ? dot(side, radius: 0.15) : arc(side, height: 0.25);
        case Mood.sleepy:
          arc(side, height: 0.28);
        case Mood.laughing:
          // Squeezed shut: > <
          canvas.drawPath(
            Path()
              ..moveTo(side * 0.6, -0.3)
              ..lineTo(side * 0.26, -0.12)
              ..lineTo(side * 0.6, 0.06),
            _line,
          );
        case Mood.thrilled:
          canvas.drawPath(
            _star(Offset(side * 0.4, -0.12), 0.27),
            Paint()..color = _red,
          );
        case Mood.surprised:
          canvas
            ..drawCircle(
              Offset(side * 0.42, -0.12),
              0.22,
              Paint()..color = const Color(0xFFFFFFFF),
            )
            ..drawCircle(
              Offset(side * 0.42, -0.12),
              0.22,
              _line..strokeWidth = 0.1,
            );
          dot(side, radius: 0.08, x: side * 0.02, y: -0.04);
        case Mood.thinking:
          dot(side, x: 0.1, y: -0.08);
          canvas.drawLine(
            Offset(side * 0.4 - 0.16, side < 0 ? -0.38 : -0.46),
            Offset(side * 0.4 + 0.2, side < 0 ? -0.4 : -0.54),
            _line,
          );
        case Mood.worried:
          dot(side);
          canvas.drawLine(
            Offset(side * 0.58, -0.32),
            Offset(side * 0.26, -0.46),
            _line,
          );
      }
    }
  }

  static Path _star(Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final point =
          center +
          Offset.fromDirection(
            (i / 5 - 0.5) * 3.14159265,
            i.isEven ? radius : radius * 0.48,
          );
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  void _mouth(Canvas canvas) {
    switch (mood) {
      case Mood.happy || Mood.thrilled || Mood.laughing:
        final wide = mood == Mood.happy ? 0.34 : 0.42;
        canvas
          ..drawPath(
            Path()
              ..moveTo(-wide, 0.2)
              ..quadraticBezierTo(
                0,
                mood == Mood.happy ? 0.95 : 1.15,
                wide,
                0.2,
              )
              ..close(),
            _fill,
          )
          ..drawPath(
            Path()
              ..moveTo(-0.2, 0.28)
              ..lineTo(0.2, 0.28),
            _line..color = const Color(0xFFFFFFFF),
          );
      case Mood.wink:
        canvas.drawPath(
          Path()
            ..moveTo(-0.28, 0.28)
            ..quadraticBezierTo(0.05, 0.66, 0.34, 0.2),
          _line,
        );
      case Mood.worried:
        canvas.drawPath(
          Path()
            ..moveTo(-0.22, 0.48)
            ..quadraticBezierTo(0, 0.2, 0.22, 0.48),
          _line,
        );
      case Mood.surprised:
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(0, 0.45),
            width: 0.3,
            height: 0.42,
          ),
          _fill,
        );
      case Mood.thinking:
        canvas.drawLine(
          const Offset(-0.14, 0.42),
          const Offset(0.24, 0.34),
          _line,
        );
      case Mood.sleepy:
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(0, 0.42),
            width: 0.22,
            height: 0.18,
          ),
          _fill,
        );
    }
  }

  @override
  bool shouldRepaint(_FacePainter old) => old.mood != mood || old.prop != prop;
}
