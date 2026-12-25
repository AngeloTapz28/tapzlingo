import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A rounded button with a pen line and a solid side below it, as in a comic.
///
/// The side hangs [depth] below the space the button takes up. A pressed
/// button has sunk by [sink], which leaves that much less of its side.
class ComicShape extends OutlinedBorder {
  const ComicShape({
    super.side,
    this.radius = double.infinity,
    this.depth = 0,
    this.sink = 0,
  });

  final double radius;
  final double depth;
  final double sink;

  RRect _face(Rect rect) => RRect.fromRectAndRadius(
    rect.shift(Offset(0, sink)),
    Radius.circular(math.min(radius, rect.shortestSide / 2)),
  );

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_face(rect));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_face(rect).deflate(side.width));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final face = _face(rect);
    if (depth > sink) {
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRRect(face.shift(Offset(0, depth - sink))),
          Path()..addRRect(face.deflate(side.width / 2)),
        ),
        Paint()..color = side.color,
      );
    }
    canvas.drawRRect(face.deflate(side.width / 2), side.toPaint());
  }

  @override
  ComicShape copyWith({BorderSide? side}) => ComicShape(
    side: side ?? this.side,
    radius: radius,
    depth: depth,
    sink: sink,
  );

  @override
  ComicShape scale(double t) => ComicShape(
    side: side.scale(t),
    radius: radius * t,
    depth: depth * t,
    sink: sink * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is ComicShape ? _between(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is ComicShape ? _between(this, b, t) : super.lerpTo(b, t);

  static ComicShape _between(ComicShape a, ComicShape b, double t) {
    double mix(double from, double to) =>
        from == to ? from : from + (to - from) * t;
    return ComicShape(
      side: BorderSide.lerp(a.side, b.side, t),
      radius: mix(a.radius, b.radius),
      depth: mix(a.depth, b.depth),
      sink: mix(a.sink, b.sink),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicShape &&
      other.side == side &&
      other.radius == radius &&
      other.depth == depth &&
      other.sink == sink;

  @override
  int get hashCode => Object.hash(side, radius, depth, sink);
}
