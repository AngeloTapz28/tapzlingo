import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/design/app_theme.dart';
import '../../../../core/design/shape_path.dart';
import 'place.dart';

part 'backdrop_painter.dart';

/// Every place is drawn on a sheet this wide, with its ground at [_ground].
const _sheet = 340.0;
const _ground = 262.0;

/// How a place fills a card. Wide cards show it larger, with less sky.
class PlaceFrame {
  const PlaceFrame(this.width, {this.ground});

  final double width;

  /// Moves the picture so that its ground is this far down.
  final double? ground;

  double get scale => width / _sheet;
  double get _lift =>
      ground == null ? math.max(0, scale - 1) * 70 : _ground * scale - ground!;

  /// Where the buildings end and the path can begin.
  double get horizon => _ground * scale - _lift;
}

const _white = Color(0xFFFFFFFF);
const _yolk = Color(0xFFFFD66B);
const _dusk = Color(0xFF2A1D3D);

/// Draws in the colours of the day, or in darker ones at night.
class _Brush {
  const _Brush(this._canvas, {required this.isNight, this.veil});

  /// Null to only ask for colours.
  final Canvas? _canvas;
  final bool isNight;

  /// Mixes every colour with this one, by this much.
  final (Color, double)? veil;

  Canvas get canvas => _canvas!;

  Color _veiled(Color color) => switch (veil) {
    (final other, final amount) => Color.lerp(
      color,
      other.withValues(alpha: color.a),
      amount,
    )!,
    null => color,
  };

  Color tone(Color day) => _veiled(isNight ? _dark(day) : day);

  static Color _dark(Color day) => Color.from(
    alpha: day.a,
    red: day.r * 0.45 + 0.02,
    green: day.g * 0.45 + 0.02,
    blue: day.b * 0.52 + 0.06,
  );

  List<Color> skyColors(Color top, Color bottom) => [
    for (final color
        in isNight
            ? const [Color(0xFF141A3C), Color(0xFF4A4676)]
            : [top, bottom])
      _veiled(color),
  ];

  /// Fills [shape]. Lights shine at night: they keep their [isLit] colour.
  void fill(String shape, Color color, {bool isLit = false}) => canvas.drawPath(
    shapePath(shape),
    Paint()..color = isLit ? color : tone(color),
  );

  void line(String shape, Color color, double width, {bool isLit = false}) =>
      canvas.drawPath(
        shapePath(shape),
        Paint()
          ..color = isLit ? color : tone(color)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width,
      );

  void at(double x, double y, double size, VoidCallback draw) {
    canvas
      ..save()
      ..translate(x, y)
      ..scale(size);
    draw();
    canvas.restore();
  }

  void sky(Color top, Color bottom) => canvas.drawRect(
    const Rect.fromLTRB(0, -80, _sheet, 330),
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: skyColors(top, bottom),
      ).createShader(const Rect.fromLTRB(0, 0, _sheet, 270)),
  );

  /// The sun, or the moon at night.
  void sun(double x, double y, double radius, Color color) {
    if (isNight) {
      canvas
        ..drawCircle(
          Offset(x, y),
          22,
          Paint()..color = _veiled(const Color(0xFFFFF0B8)),
        )
        ..drawCircle(
          Offset(x - 7, y - 6),
          5,
          Paint()..color = _veiled(const Color(0xFFECD48B)),
        );
    } else {
      canvas.drawCircle(Offset(x, y), radius, Paint()..color = _veiled(color));
    }
  }

  void window(double x, double y) => at(x, y, 1, () {
    if (isNight) return fill('M0 0h20v17h-20z', _yolk, isLit: true);
    fill('M0 0h20v17h-20z', const Color(0xFF8FD3EA));
    fill('M2 15l10-13h5l-10 13z', const Color(0x88FFFFFF));
  });

  void cloud(double x, double y, double size) => at(
    x,
    y,
    size,
    () => fill(
      'M8 30Q-6 28 2 16Q8 8 18 13Q24-3 40 4Q52 8 51 17Q66 12 68 24'
      'Q68 30 60 30Z',
      _white,
    ),
  );

  /// A cherry tree in spring, a maple in autumn.
  void tree(double x, double y, double size, {required bool isAutumn}) =>
      at(x, y, size, () {
        fill('M-6 0Q-2-30-8-58L0-48L10-62Q4-30 8 0Z', const Color(0xFF7A4C36));
        fill(
          'M-44-54Q-60-78-34-90Q-30-116-2-112Q26-120 34-94Q60-84 44-58'
          'Q30-40 0-46Q-30-38-44-54Z',
          isAutumn ? const Color(0xFFF7A04B) : const Color(0xFFFFC2D4),
        );
        fill(
          'M-38-56Q-18-46 2-56Q26-48 46-68Q48-46 24-46Q8-42 0-46Q-26-40-38-56Z',
          isAutumn ? const Color(0xFFDE7430) : const Color(0xFFF59AB6),
        );
      });

  void pine(double x, double y, double size, {bool hasSnow = false}) =>
      at(x, y, size, () {
        fill('M-4 0h8v9h-8z', const Color(0xFF6D4A34));
        fill(
          'M0-60Q8-44 20-38L12-37Q18-24 30-18L18-17Q24-6 36 0H-36'
          'Q-24-6-18-17L-30-18Q-18-24-12-37L-20-38Q-8-44 0-60Z',
          const Color(0xFF3C8A66),
        );
        if (!hasSnow) return;
        fill(
          'M0-60Q8-44 20-38L10-42L4-35L-3-42L-10-36L-20-38Q-8-44 0-60Z',
          _white,
        );
      });

  void bamboo(double x, double top, double bottom, Color color) {
    line('M$x ${top.round()}V${bottom.round()}', color, 9);
    for (var y = top + 24; y < bottom - 8; y += 34) {
      line('M${x - 4} ${y.round()}h8', const Color(0x55204A2A), 2.5);
    }
    for (var y = top + 14; y < bottom - 60; y += 52) {
      at(
        x,
        y,
        1,
        () => fill(
          'M0 0Q14-12 28-6Q14 2 0 0ZM0 4Q-12-8-26-1Q-14 7 0 4Z',
          const Color(0xFF6DB35F),
        ),
      );
    }
  }

  /// Petals or leaves, or snow without a [color]. None at the start, when
  /// everything stands still: they would hang in the air.
  void falling(
    Color? color, {
    required Size size,
    required double seconds,
    double top = 70,
  }) {
    if (seconds == 0) return;
    // More of them on a wide screen.
    final crowd = (size.width / _sheet).round().clamp(1, 4);
    final count = (color == null ? 18 : 8) * crowd;
    final snow = Paint()..color = _white.withValues(alpha: 0.9);
    for (var i = 0; i < count; i++) {
      final p = (seconds / (i.isEven ? 15 : 20) + i * 0.29) % 1;
      final x = (i * 61 + 20) % size.width + 26 * math.sin(p * 9 + i);
      final y = top + (size.height + 20 - top) * p;
      if (color == null) {
        canvas.drawCircle(Offset(x, y), 2 + i % 3 * 0.8, snow);
        continue;
      }
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(p * 9 + i);
      fill('M-6 0Q-3-6 6-4Q5 5-6 0Z', color);
      canvas.restore();
    }
  }

  /// Ground that runs on to the bottom of any card.
  void hill(String shape, Color color) => fill('${shape}V4000H0Z', color);
}

/// Everything in a place that stands still.
class PlacePainter extends CustomPainter {
  const PlacePainter({
    required this.scenery,
    required this.isNight,
    required this.rows,
    required this.rowHeight,
    this.ground,
  });

  /// How far down the ground is, as a part of the height. Null for a page,
  /// where the path begins below it.
  final double? ground;

  final Scenery scenery;
  final bool isNight;

  /// The lessons on the path, which is planted along its sides.
  final int rows;
  final double rowHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = PlaceFrame(
      size.width,
      ground: ground == null ? null : size.height * ground!,
    );
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(0, -frame._lift)
      ..scale(frame.scale);
    final brush = _Brush(canvas, isNight: isNight);
    final isAutumn = scenery.isAutumn;
    switch (scenery.place) {
      case Place.school:
        _school(brush, isAutumn);
      case Place.seaside:
        _seaside(brush, isAutumn);
      case Place.festival:
        _festival(brush, isAutumn);
      case Place.fuji:
        _fuji(brush, isAutumn);
      case Place.temple:
        _temple(brush, isAutumn);
      case Place.village:
        _village(brush, isAutumn);
    }
    // On the side of the titles, which are drawn over them.
    final step = rowHeight / frame.scale;
    for (var row = 0; row < rows; row++) {
      final x = row.isEven ? _sheet - 20.0 : 20.0;
      _plant(brush, x, _ground + step * (row + 1) + 14, row);
    }
  }

  void _plant(_Brush brush, double x, double y, int row) {
    switch (scenery.place) {
      case Place.school:
        brush.tree(x, y, 0.85, isAutumn: scenery.isAutumn);
      case Place.seaside when row.isEven:
        brush.pine(x, y, 0.9);
      case Place.seaside:
        brush.at(x + 6, y - 20, 0.9, () {
          brush
            ..fill(
              'M-22 10q18-34 44 0q-4 12-22 12t-22-12z',
              const Color(0xFFE2806A),
            )
            ..line('M0-6v24M-10-4l4 20M10-4l-4 20', const Color(0x66FFFFFF), 2);
        });
      case Place.festival:
        break;
      case Place.fuji:
        brush.pine(x, y, 1);
      case Place.temple when scenery.isAutumn:
        brush.tree(x, y, 0.85, isAutumn: true);
      case Place.temple:
        final green = brush.isNight
            ? const Color(0xFF8CCB74)
            : const Color(0xFF7DBE67);
        brush
          ..bamboo(x - 8, y - 104, y, green)
          ..bamboo(x + 9, y - 84, y + 8, const Color(0xFF93CF7B));
      case Place.village:
        brush.pine(x, y, 1, hasSnow: !scenery.isAutumn);
    }
  }

  void _school(_Brush b, bool isAutumn) {
    b
      ..sky(
        const Color(0xFF8FD6F0),
        isAutumn ? const Color(0xFFFFE1B0) : const Color(0xFFFDECCB),
      )
      ..sun(282, 128, 24, const Color(0xFFFFE48F))
      ..fill(
        'M0 212Q50 150 118 190Q190 132 262 184Q310 160 340 178V300H0Z',
        isAutumn ? const Color(0xFFF0C987) : const Color(0xFFA9DCB4),
      )
      ..fill('M62 160H278V250H62Z', const Color(0xFFFFF6E3))
      ..fill('M212 160H278V250H212Z', const Color(0xFFF0DFBD))
      ..fill('M142 132H198V250H142Z', const Color(0xFFFFFAF0))
      ..fill(
        'M134 134L170 112L206 134ZM54 152H140V162H54ZM200 152H286V162H200Z',
        const Color(0xFFC9583D),
      )
      ..fill('M159 150a11 11 0 1 0 22 0a11 11 0 1 0-22 0Z', _white, isLit: true)
      ..line('M170 143v7l5 3', const Color(0xFF2A2E2B), 2.5, isLit: true);
    for (final x in const [72.0, 106.0, 212.0, 246.0]) {
      b
        ..window(x, 172)
        ..window(x, 202);
    }
    b
      ..fill('M156 206h28v44h-28z', const Color(0xFF5A8F6B))
      ..line('M170 208v40', const Color(0xFFFFFAF0), 2.5);
    _meadow(b, isAutumn);
    b
      ..tree(26, 268, 0.95, isAutumn: isAutumn)
      ..tree(318, 262, 0.85, isAutumn: isAutumn);
  }

  void _meadow(_Brush b, bool isAutumn) {
    b
      ..hill(
        'M0 240Q170 222 340 240',
        isAutumn ? const Color(0xFFDCCB7A) : const Color(0xFF8FCE86),
      )
      ..hill(
        'M0 420Q170 380 340 440',
        isAutumn ? const Color(0xFFCDB963) : const Color(0xFF79C077),
      );
    b.hill(
      'M0 660Q170 620 340 670',
      isAutumn ? const Color(0xFFBFA853) : const Color(0xFF66B069),
    );
  }

  void _seaside(_Brush b, bool isAutumn) {
    b
      ..sky(
        isAutumn ? const Color(0xFF7CCBEE) : const Color(0xFFFF9F6E),
        isAutumn ? const Color(0xFFE6F6F2) : const Color(0xFFFFE2A0),
      )
      ..sun(86, 176, 40, const Color(0xFFFFF0B8))
      ..fill(
        'M196 200Q250 150 340 172V216H196Z',
        isAutumn ? const Color(0xFF7DB79A) : const Color(0xFFC7788A),
      )
      ..fill('M0 204H340V330H0Z', const Color(0xFF3F9FB8))
      ..fill('M0 262H340V282H0Z', const Color(0xFF7B6A63))
      ..line('M0 267H340', const Color(0xFFD8CFC4), 3)
      ..hill('M0 282H340', const Color(0xFFF3D79B))
      ..fill('M0 282H340V294H0Z', _white)
      ..fill('M0 294H340V300H0Z', _yolk)
      ..hill('M0 440Q170 400 340 460', const Color(0xFFEBC681));
    b.hill('M0 680Q170 640 340 700', const Color(0xFFE2B86E));
  }

  void _festival(_Brush b, bool isAutumn) {
    // Always an evening, only a later one at night.
    const red = Color(0xFFE2473F);
    b
      ..sky(
        isAutumn ? const Color(0xFF12344F) : const Color(0xFF1D1B4B),
        isAutumn ? const Color(0xFF2F7F86) : const Color(0xFF6B3F86),
      )
      ..sun(60, 132, 24, const Color(0xFFFFF0B8))
      ..fill(
        'M0 236Q80 180 170 216Q260 176 340 226V320H0Z',
        isAutumn ? const Color(0xFF1D4A5C) : const Color(0xFF3B2A63),
      )
      ..fill(
        'M112 168h14l-4 112h-14zM214 168h14l4 112h-14z'
        'M106 192H234V204H106Z',
        const Color(0xFFD8402F),
      )
      ..fill('M88 150Q170 168 252 150L256 166Q170 182 84 166Z', red)
      ..fill('M84 144Q170 162 256 144L258 151Q170 169 82 151Z', _dusk)
      ..hill(
        'M0 268Q170 250 340 268',
        isAutumn ? const Color(0xFF2F6E72) : const Color(0xFF3F4F8C),
      )
      ..hill(
        'M0 430Q170 390 340 450',
        isAutumn ? const Color(0xFF285F64) : const Color(0xFF364379),
      );
    for (final x in const [4.0, 256.0]) {
      b.at(x, 0, 1, () {
        b
          ..fill('M4 236h72v40H4z', const Color(0xFF8A5A34))
          ..fill('M4 236h72v14H4z', const Color(0xFFFFE9AD), isLit: true)
          ..fill('M4 252h72v6H4z', _yolk);
        for (var i = 0; i < 6; i++) {
          b.at(
            i * 13.4,
            0,
            1,
            () => b.fill(
              'M0 214h13.4v18q-6.7 9-13.4 0z',
              i.isEven ? red : _white,
            ),
          );
        }
      });
    }
  }

  void _fuji(_Brush b, bool isAutumn) {
    b
      ..sky(
        isAutumn ? const Color(0xFFFFB48A) : const Color(0xFF7CC6EC),
        isAutumn ? const Color(0xFFFFE9C2) : const Color(0xFFFBE3EA),
      )
      ..sun(
        284,
        132,
        22,
        isAutumn ? const Color(0xFFFFF3C4) : const Color(0xFFFFE48F),
      )
      ..fill(
        'M-20 270Q80 226 138 112Q170 100 202 112Q260 226 360 270Z',
        isAutumn ? const Color(0xFFC4654F) : const Color(0xFF5F86BD),
      )
      ..fill(
        'M202 112Q260 226 360 270H230Q200 180 180 106Q192 107 202 112Z',
        isAutumn ? const Color(0xFFA34D42) : const Color(0xFF4A6DA3),
      )
      ..fill(
        'M138 112Q170 100 202 112Q214 138 226 158Q214 150 206 166'
        'Q196 148 186 172Q174 150 162 170Q152 148 140 164Q130 152 114 158'
        'Q128 134 138 112Z',
        _white,
      )
      ..fill('M0 262H340V360H0Z', const Color(0xFF79C9DD))
      ..pine(28, 280, 0.8)
      ..pine(66, 276, 0.6)
      ..pine(314, 280, 0.9)
      ..hill(
        'M0 316Q90 290 190 312T340 304',
        isAutumn ? const Color(0xFFE3C878) : const Color(0xFF9ED28B),
      )
      ..hill(
        'M0 450Q170 410 340 470',
        isAutumn ? const Color(0xFFD4B562) : const Color(0xFF87C47C),
      );
    b.hill(
      'M0 690Q170 650 340 710',
      isAutumn ? const Color(0xFFC6A552) : const Color(0xFF74B56C),
    );
  }

  void _temple(_Brush b, bool isAutumn) {
    const roof = Color(0xFF41586B);
    const wall = Color(0xFFFFF3DF);
    const red = Color(0xFFC94A38);
    b
      ..sky(
        isAutumn ? const Color(0xFFFFD9A0) : const Color(0xFFA6E0D4),
        isAutumn ? const Color(0xFFFFF1D6) : const Color(0xFFFBF5D6),
      )
      ..sun(70, 134, 22, const Color(0xFFFFF0B8))
      ..fill(
        'M0 220Q70 160 150 200Q240 150 340 206V300H0Z',
        isAutumn ? const Color(0xFFF2B872) : const Color(0xFFB4DDA6),
      )
      ..line('M170 84V116', const Color(0xFFB98A2F), 4)
      ..line('M164 94h12M165 101h10', const Color(0xFFB98A2F), 3);
    // Three storeys, each roof a little wider than the one above it.
    for (final (y, size) in const [(112.0, 0.8), (152.0, 0.95), (194.0, 1.1)]) {
      b.at(170, y, size, () {
        b
          ..fill('M-34 20h68v32h-68z', wall)
          ..fill('M12 20h22v32h-22z', const Color(0xFFEBD8B4))
          ..fill(
            'M-34 20h5v32h-5zM-12 20h5v32h-5zM7 20h5v32h-5zM29 20h5v32h-5z',
            red,
          )
          ..fill('M-5 28h10v24h-10z', _yolk, isLit: b.isNight)
          ..fill(
            'M-66 18Q-38 16-26 0H26Q38 16 66 18Q64 26 56 26H-56Q-64 26-66 18Z',
            roof,
          )
          ..fill('M-56 22H56V26H-56Z', red);
      });
    }
    b.fill('M118 248h104v10h-104z', const Color(0xFFB9B4A6));
    _meadow(b, isAutumn);
    if (isAutumn) {
      b
        ..tree(30, 268, 0.95, isAutumn: true)
        ..tree(312, 266, 0.9, isAutumn: true);
    } else {
      for (final (x, top) in const [
        (12.0, 96.0),
        (34.0, 120.0),
        (58.0, 150.0),
        (286.0, 150.0),
        (308.0, 112.0),
        (330.0, 92.0),
      ]) {
        b.bamboo(x, top, 262, const Color(0xFF7DBE67));
      }
    }
  }

  void _village(_Brush b, bool isAutumn) {
    final snow = isAutumn ? const Color(0xFFEBCB7E) : const Color(0xFFF3F7FD);
    b
      ..sky(
        isAutumn ? const Color(0xFF9AD3EA) : const Color(0xFF9DB9E3),
        isAutumn ? const Color(0xFFFDEBC8) : const Color(0xFFF6E6F0),
      )
      ..sun(56, 130, 20, const Color(0xFFFFF3C4))
      ..fill(
        'M0 226L66 140L112 190L176 112L240 188L286 146L340 206V300H0Z',
        isAutumn ? const Color(0xFFD79A5B) : const Color(0xFF8FA6CC),
      )
      ..fill(
        'M66 140L84 160L72 158L64 166L50 161ZM176 112L200 141L186 138'
        'L176 150L164 139L153 140ZM286 146L300 160L288 160L280 166L270 161Z',
        _white,
      );
    for (final (x, y, size) in const [
      (92.0, 252.0, 1.0),
      (244.0, 256.0, 1.15),
    ]) {
      b.at(x, y, size, () {
        b
          ..fill('M-32-30h64v34h-64z', const Color(0xFF8A5F40))
          ..fill('M10-30h22v34h-22z', const Color(0xFF6F4A31))
          ..fill('M-8-20h16v24h-16z', const Color(0xFF4F3423))
          ..fill('M-26-20h12v12h-12zM14-20h12v12h-12z', _yolk, isLit: true)
          ..fill('M-46-24L-6-84H6L46-24Z', const Color(0xFFA9794D))
          ..fill('M6-84L46-24H18L-2-84Z', const Color(0xFF8E6340))
          ..fill('M-6-56h12v10h-12z', _yolk, isLit: true);
        if (isAutumn) return;
        b.fill(
          'M-48-24L-8-86Q0-92 8-86L48-24Q40-18 34-26Q26-20 20-32'
          'Q10-40 4-62Q-4-40-16-36Q-24-22-32-28Q-40-18-48-24Z',
          _white,
        );
      });
    }
    b
      ..hill('M0 250Q170 232 340 252', snow)
      ..hill(
        'M0 420Q170 380 340 440',
        isAutumn ? const Color(0xFFDFBB69) : const Color(0xFFE4EDFA),
      );
    b.hill(
      'M0 660Q170 620 340 670',
      isAutumn ? const Color(0xFFD2AB59) : const Color(0xFFD3E1F5),
    );
  }

  @override
  bool shouldRepaint(PlacePainter old) =>
      old.scenery != scenery ||
      old.isNight != isNight ||
      old.rows != rows ||
      old.ground != ground ||
      old.rowHeight != rowHeight;
}

/// Everything that moves: clouds, the train, lanterns, fireworks and whatever
/// falls from the sky.
class PlaceMotionPainter extends CustomPainter {
  const PlaceMotionPainter({
    required this.scenery,
    required this.isNight,
    required this.time,
    this.ground,
  }) : super(repaint: time);

  /// As in [PlacePainter].
  final double? ground;

  /// The movements start again together after this many seconds, so every one
  /// of them has to fit into it a whole number of times.
  static const loop = Duration(seconds: 60);

  final Scenery scenery;
  final bool isNight;

  /// From 0 to 1 in one [loop], or standing still at 0.
  final Animation<double> time;

  double get _seconds => time.value * loop.inSeconds;

  /// Goes from 0 to 1 and starts again.
  double _cycle(double seconds, [double offset = 0]) =>
      (_seconds / seconds + offset) % 1;

  /// Goes back and forth between -1 and 1.
  double _sway(double seconds, [double offset = 0]) =>
      math.sin((_seconds / seconds + offset) * 2 * math.pi);

  @override
  void paint(Canvas canvas, Size size) {
    final frame = PlaceFrame(
      size.width,
      ground: ground == null ? null : size.height * ground!,
    );
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(0, -frame._lift)
      ..scale(frame.scale);
    final height = (size.height + frame._lift) / frame.scale;
    final brush = _Brush(canvas, isNight: isNight);
    final isAutumn = scenery.isAutumn;
    void fall(Color? color) =>
        brush.falling(color, size: Size(_sheet, height), seconds: _seconds);
    if (isNight && scenery.place != Place.festival) _stars(canvas);
    switch (scenery.place) {
      case Place.school:
        brush
          ..cloud(30 + 22 * _sway(60), 104, 1)
          ..cloud(200 + 30 * _sway(60, 0.4), 96, 0.7);
        fall(isAutumn ? const Color(0xFFF08A3C) : const Color(0xFFFFB3C9));
      case Place.seaside:
        brush
          ..cloud(206 + 26 * _sway(60), 100, 0.95)
          ..cloud(20 + 18 * _sway(60, 0.5), 112, 0.6);
        _waves(brush, const [
          (56, 218, 60),
          (66, 232, 40),
          (190, 226, 34),
          (240, 242, 50),
        ]);
        _train(brush);
        _sign(brush);
      case Place.festival:
        _stars(canvas);
        _firework(brush, 270, 138, _yolk, 0);
        _firework(brush, 130, 128, const Color(0xFFFF8FAB), 0.33);
        _firework(brush, 206, 116, const Color(0xFF8FE3C8), 0.66);
        for (var y = 300.0; y < height - 40; y += 220) {
          _lanterns(brush, y);
        }
      case Place.fuji:
        brush
          ..cloud(30 + 34 * _sway(60), 190, 1.05)
          ..cloud(226 + 26 * _sway(60, 0.4), 202, 0.8);
        _waves(brush, const [(120, 276, 70), (150, 290, 50), (246, 284, 40)]);
        fall(isAutumn ? const Color(0xFFF08A3C) : const Color(0xFFFFB3C9));
      case Place.temple:
        brush.cloud(214 + 26 * _sway(60), 104, 0.8);
        fall(isAutumn ? const Color(0xFFE2573F) : const Color(0xFF8FC97A));
      case Place.village:
        brush.cloud(230 + 26 * _sway(60), 98, 0.9);
        if (isAutumn) {
          fall(const Color(0xFFE2773F));
        } else {
          fall(null);
        }
    }
  }

  void _stars(Canvas canvas) {
    const places = [
      (120.0, 98.0),
      (214.0, 108.0),
      (304.0, 100.0),
      (250.0, 146.0),
      (22.0, 164.0),
      (108.0, 118.0),
      (322.0, 160.0),
    ];
    for (final (index, (x, y)) in places.indexed) {
      canvas.drawCircle(
        Offset(x, y),
        2,
        Paint()
          ..color = _white.withValues(alpha: 0.65 + 0.3 * _sway(4, index / 7)),
      );
    }
  }

  void _waves(_Brush brush, List<(double, double, double)> waves) {
    for (final (index, (x, y, length)) in waves.indexed) {
      final shift = 7 * _sway(6, index / 5);
      brush.at(
        x + shift,
        y,
        1,
        () => brush.canvas.drawLine(
          Offset.zero,
          Offset(length, 0),
          Paint()
            ..color = brush.tone(const Color(0xCCFFF6DC))
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 3.5,
        ),
      );
    }
  }

  void _train(_Brush brush) {
    // It passes in eight of twelve seconds, and waits halfway at rest.
    final passed = time.isAnimating || time.value > 0
        ? math.min(1, _cycle(12) * 1.5)
        : 0.45;
    brush.at(-330 + 690.0 * passed, 0, 1, () {
      brush
        ..fill(
          'M10 216Q10 208 20 208H286Q304 210 310 236V260H10Z',
          const Color(0xFFFDFAF0),
        )
        ..fill('M10 240H310V250H10Z', const Color(0xFF1B7F45))
        ..fill(
          'M40 258a9 9 0 0 0 18 0zM240 258a9 9 0 0 0 18 0z',
          const Color(0xFF3A3F3C),
        );
      final glass = isNight ? _yolk : const Color(0xFF7FC9E4);
      for (var x = 24; x < 260; x += 42) {
        brush.fill('M$x 217h30v16h-30z', glass, isLit: isNight);
      }
      brush.fill('M276 217H294Q300 224 302 234H276Z', glass, isLit: isNight);
    });
  }

  /// えき is the word for station.
  void _sign(_Brush brush) {
    brush
      ..fill('M282 176h7v122h-7z', const Color(0xFF5C4A44))
      ..fill('M246 172h80v30h-80z', _white, isLit: true)
      ..fill('M248 192h76v8h-76z', const Color(0xFF1B7F45));
    final text = TextPainter(
      text: TextSpan(
        text: 'えき',
        style: AppType.japanese(13, color: const Color(0xFF2A2E2B)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(
      brush.canvas,
      Offset(286 - text.width / 2, 182 - text.height / 2),
    );
    text.dispose();
  }

  void _firework(_Brush brush, double x, double y, Color color, double start) {
    // Standing still, all of them are open.
    final p = time.value == 0 ? 0.4 : _cycle(4, start);
    if (p > 0.75) return;
    final size = Curves.easeOut.transform(math.min(1, p / 0.45));
    final fade = p < 0.45 ? 1.0 : 1 - (p - 0.45) / 0.3;
    final paint = Paint()
      ..color = color.withValues(alpha: fade)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    brush.at(x, y, size * 0.8, () {
      for (var i = 0; i < 12; i++) {
        final ray = Offset.fromDirection(i * math.pi / 6);
        brush.canvas.drawLine(ray * 12, ray * 34, paint);
      }
    });
  }

  void _lanterns(_Brush brush, double y) {
    brush.line('M0 ${y.round()}q90 40 170 6t170-6', _dusk, 2.5);
    const lanterns = [
      (24.0, 11.0, Color(0xFFFF9D5C)),
      (70.0, 23.0, _yolk),
      (270.0, 1.0, Color(0xFFFF7A7A)),
      (318.0, 1.0, _yolk),
    ];
    for (final (index, (x, drop, color)) in lanterns.indexed) {
      brush.canvas
        ..save()
        ..translate(x, y + drop)
        ..rotate(0.12 * _sway(5, index / 4));
      brush
        ..line('M0-2V6', _dusk, 2)
        ..fill(
          'M-13 12Q-17 24-13 36Q0 42 13 36Q17 24 13 12Q0 6-13 12Z',
          color,
          isLit: true,
        )
        ..line('M-14 20H14M-15 28H15', const Color(0x33000000), 2)
        ..fill('M-6 6H6V10H-6ZM-6 38H6V42H-6Z', _dusk);
      brush.canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PlaceMotionPainter old) =>
      old.scenery != scenery || old.isNight != isNight || old.time != time;
}
