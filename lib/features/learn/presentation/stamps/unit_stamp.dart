import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_theme.dart';
import '../../../../core/design/shape_path.dart';
import '../../../../core/utils/local_date.dart';
import '../../domain/course.dart';
import '../places/place.dart';

/// The paper of the travel book. It stays light at night, as ink needs it.
const stampPaper = Color(0xFFFFFAF0);

/// What the place is called on its stamp: Japanese, reading and English.
(String, String, String) stampName(Place place) => switch (place) {
  Place.school => ('学校', 'がっこう', 'School'),
  Place.seaside => ('海', 'うみ', 'Sea'),
  Place.festival => ('お祭り', 'おまつり', 'Festival'),
  Place.fuji => ('富士山', 'ふじさん', 'Mount Fuji'),
  Place.temple => ('お寺', 'おてら', 'Temple'),
  Place.village => ('村', 'むら', 'Village'),
};

/// The stamp of a unit's place, like the ones at Japanese stations.
/// Decorative: the unit is always named beside it.
class UnitStamp extends StatelessWidget {
  const UnitStamp({
    required this.unit,
    required this.size,
    this.day,
    super.key,
  });

  final CourseUnit unit;
  final double size;

  /// Written on the stamp. Left out where it would be too small to read.
  final LocalDate? day;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      // Nobody stamps quite straight.
      angle: (unit.number * 37 % 11 - 5) * 0.022,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          painter: _StampPainter(
            scenery: sceneryOf(unit.id, unit.number),
            stage: unit.stage,
            number: unit.number,
            day: day,
          ),
        ),
      ),
    ),
  );
}

/// The outline of a stamp's place in the book, still to be earned.
class EmptyStamp extends StatelessWidget {
  const EmptyStamp({required this.unit, required this.size, super.key});

  final CourseUnit unit;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _EmptyPainter(unit.stage, unit.number),
    ),
  );
}

/// Each stage has a shape of its own, on a sheet of 200 by 200.
Path _outline(Stage stage, double inset) {
  const center = Offset(100, 100);
  final radius = 96 - inset;
  Path corners(int count, {double turn = 0}) => Path()
    ..addPolygon([
      for (var i = 0; i < count; i++)
        center + Offset.fromDirection((i + turn) / count * 2 * math.pi, radius),
    ], true);
  return switch (stage) {
    Stage.hiragana =>
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    Stage.katakana => corners(8, turn: 0.5),
    Stage.words => _flower(center, radius),
    Stage.grammar =>
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: center, radius: radius * 0.9),
          Radius.circular(26 - inset * 0.6),
        ),
      ),
    Stage.kanji => corners(6),
    Stage.conversations =>
      Path()..addOval(
        Rect.fromCenter(
          center: center,
          width: radius * 2,
          height: radius * 1.72,
        ),
      ),
  };
}

/// A round shape with twelve soft waves.
Path _flower(Offset center, double radius) {
  final path = Path();
  for (var i = 0; i <= 144; i++) {
    final angle = i / 144 * 2 * math.pi;
    final point =
        center +
        Offset.fromDirection(
          angle,
          radius * (0.955 + 0.045 * math.cos(angle * 12)),
        );
    i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
  }
  return path..close();
}

/// In one colour, on a sheet of 80 by 80.
String _motif(Place place) => switch (place) {
  Place.school =>
    'M6 64V38H28V26L24 26L40 10L56 26L52 26V38H74V64H47V50H33V64Z'
        'M13 44V52H22V44ZM58 44V52H67V44ZM40 21A5 5 0 1 0 40 31A5 5 0 1 0 40 21Z',
  Place.seaside =>
    'M8 24H46Q66 25 74 42Q76 50 68 50H8ZM14 30V38H24V30ZM30 30V38H40V30Z'
        'M46 30V38H62Q56 31 46 30Z'
        'M4 60Q12 52 20 60Q28 52 36 60Q44 52 52 60Q60 52 68 60Q72 56 76 58V64'
        'Q72 62 68 66Q60 58 52 66Q44 58 36 66Q28 58 20 66Q12 58 4 66Z',
  Place.festival =>
    'M4 12Q40 22 76 12L73 24Q40 32 7 24ZM18 27H27V68H18ZM53 27H62V68H53Z'
        'M11 36H69V43H11ZM36 28H44V37H36Z',
  Place.fuji =>
    'M4 64L30 20H50L76 64ZM33 24L25 38L32 35L37 42L42 35L48 41L55 38L47 24Z',
  Place.temple =>
    'M38 4H42V14H38ZM18 24Q34 20 40 12Q46 20 62 24V28H18ZM28 28H52V36H28Z'
        'M10 46Q32 42 38 36H42Q48 42 70 46V50H10ZM22 50H58V66H22Z'
        'M35 54V66H45V54Z',
  Place.village =>
    'M4 42L30 10H50L76 42L70 46H10ZM16 46H64V66H16ZM22 51V59H33V51Z'
        'M47 51V59H58V51ZM36 51V66H44V51Z',
};

class _StampPainter extends CustomPainter {
  const _StampPainter({
    required this.scenery,
    required this.stage,
    required this.number,
    required this.day,
  });

  final Scenery scenery;
  final Stage stage;
  final int number;
  final LocalDate? day;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = scenery.place.accent;
    canvas
      ..save()
      ..scale(size.width / 200)
      // One layer, so that the worn spots go through all of the ink.
      ..saveLayer(const Rect.fromLTWH(-8, -8, 216, 216), Paint());
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(_outline(stage, 0), line..strokeWidth = 6)
      ..drawPath(_outline(stage, 10), line..strokeWidth = 2);
    final hasDay = day != null;
    canvas
      ..save()
      ..translate(48, hasDay ? 34 : 38)
      ..scale(1.3)
      ..drawPath(
        shapePath(_motif(scenery.place))..fillType = PathFillType.evenOdd,
        Paint()..color = ink,
      )
      ..restore();
    _text(canvas, '$number', const Offset(100, 27), 17, ink);
    final (name, _, _) = stampName(scenery.place);
    _text(canvas, name, Offset(100, hasDay ? 137 : 146), 27, ink);
    if (day case final day?) {
      _text(
        canvas,
        '${day.year}.${day.month}.${day.day}',
        const Offset(100, 163),
        16,
        ink,
      );
    }
    // The season, where stations put their own mark.
    final season = scenery.isAutumn
        ? '秋'
        : scenery.place == Place.village
        ? '冬'
        : '春';
    _text(canvas, season, const Offset(33, 100), 16, ink);
    _text(canvas, season, const Offset(167, 100), 16, ink);
    final random = math.Random(number);
    final worn = Paint()..blendMode = BlendMode.dstOut;
    for (var i = 0; i < 70; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * 200, random.nextDouble() * 200),
        0.6 + random.nextDouble() * 1.7,
        worn
          ..color = Colors.black.withValues(
            alpha: 0.35 + 0.5 * random.nextDouble(),
          ),
      );
    }
    canvas
      ..restore()
      ..restore();
  }

  static void _text(
    Canvas canvas,
    String text,
    Offset center,
    double size,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: AppType.japanese(size, color: color).copyWith(height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, center - painter.size.center(Offset.zero))
      ..dispose();
  }

  @override
  bool shouldRepaint(_StampPainter old) =>
      old.scenery != scenery ||
      old.stage != stage ||
      old.number != number ||
      old.day != day;
}

class _EmptyPainter extends CustomPainter {
  const _EmptyPainter(this.stage, this.number);

  static const _pencil = Color(0xFFB9AF9A);

  final Stage stage;
  final int number;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 200);
    final line = Paint()
      ..color = _pencil
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    for (final edge in _outline(stage, 2).computeMetrics()) {
      for (var at = 0.0; at < edge.length; at += 20) {
        canvas.drawPath(edge.extractPath(at, at + 10), line);
      }
    }
    _StampPainter._text(canvas, '$number', const Offset(100, 100), 52, _pencil);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EmptyPainter old) =>
      old.stage != stage || old.number != number;
}
