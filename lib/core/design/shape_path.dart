import 'dart:ui';

final _paths = <String, Path>{};
final _tokens = RegExp(r'[A-Za-z]|-?(?:\d+\.?\d*|\.\d+)');

/// The shape described by [data], written like the path of an SVG file.
/// Knows every command but S. Each shape is only read once.
Path shapePath(String data) => _paths[data] ??= _read(data);

Path _read(String data) {
  final tokens = [for (final match in _tokens.allMatches(data)) match[0]!];
  final path = Path();
  var next = 0;
  var command = '';
  var at = Offset.zero;
  var start = Offset.zero;
  // The last control point of a Q, which a following T mirrors.
  Offset? control;

  double number() => double.parse(tokens[next++]);

  while (next < tokens.length) {
    if (tokens[next].startsWith(RegExp('[A-Za-z]'))) {
      command = tokens[next++];
    } else if (command == 'M') {
      command = 'L';
    } else if (command == 'm') {
      command = 'l';
    }
    final from = command == command.toLowerCase() ? at : Offset.zero;
    Offset point() => from + Offset(number(), number());
    Offset? bend;
    switch (command.toUpperCase()) {
      case 'M':
        at = start = point();
        path.moveTo(at.dx, at.dy);
      case 'L':
        at = point();
        path.lineTo(at.dx, at.dy);
      case 'H':
        at = Offset(from.dx + number(), at.dy);
        path.lineTo(at.dx, at.dy);
      case 'V':
        at = Offset(at.dx, from.dy + number());
        path.lineTo(at.dx, at.dy);
      case 'C':
        final a = point();
        final b = point();
        at = point();
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, at.dx, at.dy);
      case 'Q':
        bend = point();
        at = point();
        path.quadraticBezierTo(bend.dx, bend.dy, at.dx, at.dy);
      case 'T':
        bend = control == null ? at : at * 2 - control;
        at = point();
        path.quadraticBezierTo(bend.dx, bend.dy, at.dx, at.dy);
      case 'A':
        final radius = Radius.elliptical(number(), number());
        final rotation = number();
        final large = number() != 0;
        final clockwise = number() != 0;
        at = point();
        path.arcToPoint(
          at,
          radius: radius,
          rotation: rotation,
          largeArc: large,
          clockwise: clockwise,
        );
      case 'Z':
        path.close();
        at = start;
      default:
        throw FormatException('Not a shape', data);
    }
    control = bend;
  }
  return path;
}
