import 'dart:math';

/// Points in a square of [Stroke.size] units, however large it is drawn.
typedef InkPoint = ({double x, double y});

/// One stroke of a character, from where the pen lands to where it lifts.
class Stroke {
  const Stroke(this.points);

  /// Reads "x y x y …", the form used in strokes.json.
  factory Stroke.parse(String text) {
    final numbers = text.split(' ').map(double.parse).toList();
    return Stroke([
      for (var i = 0; i < numbers.length; i += 2)
        (x: numbers[i], y: numbers[i + 1]),
    ]);
  }

  static const size = 1090.0;

  final List<InkPoint> points;

  /// The small circle of ぱ, which ends where it starts.
  bool get isCircle =>
      _distance(points.first, points.last) < size * 0.05 &&
      length > size * 0.14;

  /// A touch that hardly moved: a slip of the hand rather than a try.
  bool get isTap => length < size * 0.05;

  double get length {
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total += _distance(points[i - 1], points[i]);
    }
    return total;
  }

  /// Whether [drawn] is this stroke, drawn well enough by a finger or mouse.
  ///
  /// Judges the start, the end, the path between them and so the direction,
  /// but not the neatness: this teaches the order, not calligraphy.
  bool matches(Stroke drawn) {
    if (drawn.points.isEmpty) return false;
    final mine = _resample(points);
    final theirs = _resample(drawn.points);
    if (isCircle) return _isSameCircle(mine, theirs);
    if (_distance(mine.first, theirs.first) > size * 0.22) return false;
    if (_distance(mine.last, theirs.last) > size * 0.24) return false;
    final long = length;
    // A dot has no direction or length worth judging.
    if (long > size * 0.14) {
      // Measured on the evenly spaced points: a shaky hand draws a line that
      // is much longer than it looks.
      final ratio = Stroke(theirs).length / Stroke(mine).length;
      if (ratio < 0.5 || ratio > 1.9) return false;
      final along =
          (mine.last.x - mine.first.x) * (theirs.last.x - theirs.first.x) +
          (mine.last.y - mine.first.y) * (theirs.last.y - theirs.first.y);
      if (along <= 0) return false;
    }
    var total = 0.0;
    for (var i = 0; i < mine.length; i++) {
      total += _distance(mine[i], theirs[i]);
    }
    return total / mine.length < size * 0.13;
  }

  /// People draw circles from any point and in either direction, so only the
  /// place, the size and being closed count.
  static bool _isSameCircle(List<InkPoint> mine, List<InkPoint> theirs) {
    InkPoint centre(List<InkPoint> points) => (
      x: points.map((p) => p.x).reduce((a, b) => a + b) / points.length,
      y: points.map((p) => p.y).reduce((a, b) => a + b) / points.length,
    );
    final ratio = Stroke(theirs).length / Stroke(mine).length;
    return _distance(centre(mine), centre(theirs)) < size * 0.13 &&
        _distance(theirs.first, theirs.last) < size * 0.12 &&
        ratio > 0.5 &&
        ratio < 2.2;
  }

  static double _distance(InkPoint a, InkPoint b) =>
      sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2));

  /// Sixteen points, evenly spaced along the way.
  static List<InkPoint> _resample(List<InkPoint> points) {
    const count = 16;
    final total = Stroke(points).length;
    if (total == 0) return List.filled(count, points.first);
    final result = <InkPoint>[points.first];
    var walked = 0.0;
    for (var i = 1; i < points.length; i++) {
      final from = points[i - 1];
      final to = points[i];
      final step = _distance(from, to);
      while (step > 0 &&
          result.length < count - 1 &&
          walked + step >= total * result.length / (count - 1)) {
        final t = (total * result.length / (count - 1) - walked) / step;
        result.add((
          x: from.x + (to.x - from.x) * t,
          y: from.y + (to.y - from.y) * t,
        ));
      }
      walked += step;
    }
    while (result.length < count) {
      result.add(points.last);
    }
    return result;
  }
}
