part of 'place_painter.dart';

typedef _Tones = ({
  Color top,
  Color bottom,
  Color far,
  Color middle,
  Color near,
});

const _spring = (
  top: Color(0xFFBDE8F6),
  bottom: Color(0xFFFFF1DA),
  far: Color(0xFFD3EFCC),
  middle: Color(0xFFC1E7B9),
  near: Color(0xFFB4E0AE),
);
const _autumn = (
  top: Color(0xFFC6E8F3),
  bottom: Color(0xFFFFEBC8),
  far: Color(0xFFF7DDA6),
  middle: Color(0xFFF2D99F),
  near: Color(0xFFEBCF8E),
);

/// A place seen from far away: quiet enough to read and answer in front of.
class BackdropPainter extends CustomPainter {
  const BackdropPainter({
    required this.scenery,
    required this.isNight,
    required this.paper,
  });

  final Scenery scenery;
  final bool isNight;

  /// The colour of an empty page, which everything here is mixed with.
  final Color paper;

  static _Tones _tones(Scenery scenery) => switch (scenery.place) {
    Place.seaside => (
      top: scenery.isAutumn ? const Color(0xFFBCE7F5) : const Color(0xFFFFDCC4),
      bottom: const Color(0xFFFFF3D0),
      far: const Color(0xFFACE0EA),
      middle: const Color(0xFFFAE6BB),
      near: const Color(0xFFF3D9A2),
    ),
    Place.festival => const (
      top: Color(0xFFE3D8FA),
      bottom: Color(0xFFFFE9DA),
      far: Color(0xFFE4DAF9),
      middle: Color(0xFFE1D7F9),
      near: Color(0xFFD9CDF6),
    ),
    Place.village when !scenery.isAutumn => const (
      top: Color(0xFFCFE0F6),
      bottom: Color(0xFFFBEEF4),
      far: Color(0xFFCAD9F0),
      middle: Color(0xFFF0F6FF),
      near: Color(0xFFE2ECFB),
    ),
    _ => scenery.isAutumn ? _autumn : _spring,
  };

  /// Every colour that text can stand on.
  @visibleForTesting
  List<Color> get grounds {
    final brush = _brush(null);
    final tones = _tones(scenery);
    return [
      ...brush.skyColors(tones.top, tones.bottom),
      for (final tone in [tones.far, tones.middle, tones.near])
        brush.tone(tone),
    ];
  }

  _Brush _brush(Canvas? canvas) =>
      _Brush(canvas, isNight: isNight, veil: (paper, isNight ? 0.6 : 0.52));

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    canvas.clipRect(Offset.zero & size);
    final brush = _brush(canvas);
    final tones = _tones(scenery);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: brush.skyColors(tones.top, tones.bottom),
        ).createShader(Offset.zero & size),
    );
    brush.sun(width * 0.84, 92, 34, const Color(0xFFFFEFA8));

    // Hills over the lowest part, as wide as the window.
    void hill(double left, double top, double right, Color color) {
      canvas.drawPath(
        Path()
          ..moveTo(0, height - left)
          ..quadraticBezierTo(width / 2, height - top, width, height - right)
          ..lineTo(width, height)
          ..lineTo(0, height)
          ..close(),
        Paint()..color = brush.tone(color),
      );
    }

    hill(210, 330, 220, tones.far);
    hill(170, 210, 130, tones.middle);
    final size1 = width < 600 ? 0.9 : 1.4;
    _plant(brush, width * 0.07, height - 128, size1);
    _plant(brush, width * 0.95, height - 112, size1 * 0.9);
    hill(84, 130, 96, tones.near);
  }

  void _plant(_Brush brush, double x, double y, double size) =>
      switch (scenery) {
        (place: Place.school, :final isAutumn) => brush.tree(
          x,
          y,
          size,
          isAutumn: isAutumn,
        ),
        (place: Place.temple, isAutumn: true) => brush.tree(
          x,
          y,
          size,
          isAutumn: true,
        ),
        (place: Place.temple, isAutumn: false) =>
          brush
            ..bamboo(x - 9, y - 150, y + 20, const Color(0xFF7DBE67))
            ..bamboo(x + 10, y - 110, y + 20, const Color(0xFF93CF7B)),
        (place: Place.village, :final isAutumn) => brush.pine(
          x,
          y,
          size * 1.4,
          hasSnow: !isAutumn,
        ),
        _ => brush.pine(x, y, size * 1.4),
      };

  @override
  bool shouldRepaint(BackdropPainter old) =>
      old.scenery != scenery || old.isNight != isNight || old.paper != paper;
}

/// Clouds, and petals, leaves or snow, in front of a [BackdropPainter].
class BackdropMotionPainter extends CustomPainter {
  const BackdropMotionPainter({
    required this.scenery,
    required this.isNight,
    required this.paper,
    required this.time,
  }) : super(repaint: time);

  final Scenery scenery;
  final bool isNight;
  final Color paper;
  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final brush = _Brush(
      canvas,
      isNight: isNight,
      veil: (paper, isNight ? 0.45 : 0.1),
    );
    final seconds = time.value * PlaceMotionPainter.loop.inSeconds;
    final drift = math.sin(time.value * 2 * math.pi);
    final far = size.width - 110;
    brush
      ..cloud(far * 0.08 + 24 * drift, 64, 1)
      ..cloud(far * 0.62 - 30 * drift, 128, 0.8);
    if (size.width > 700) brush.cloud(far * 0.36 + 20 * drift, 96, 1.2);
    brush.falling(
      switch (scenery) {
        (place: Place.village, isAutumn: false) => null,
        (place: _, isAutumn: true) => const Color(0xFFF2A25E),
        (place: Place.temple, isAutumn: _) => const Color(0xFF9AD086),
        _ => const Color(0xFFFFA9C2),
      },
      size: size,
      seconds: seconds,
      top: -20,
    );
  }

  @override
  bool shouldRepaint(BackdropMotionPainter old) =>
      old.scenery != scenery ||
      old.isNight != isNight ||
      old.paper != paper ||
      old.time != time;
}
