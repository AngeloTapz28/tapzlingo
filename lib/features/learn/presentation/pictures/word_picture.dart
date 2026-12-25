import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/shape_path.dart';

part 'drawings.dart';

/// Whether there is a drawing for the word with this id. Words such as
/// "thank you" or "tomorrow" have none.
bool hasPicture(String? wordId) => _drawings.containsKey(wordId);

@visibleForTesting
Iterable<String> get drawnWords => _drawings.keys;

/// A small drawing of what a word means, on a coloured card.
///
/// Decorative: the meaning is always written beside it.
class WordPicture extends StatelessWidget {
  const WordPicture(this.wordId, {required this.size, super.key});

  final String wordId;
  final double size;

  static const _papers = [
    Color(0xFFCDEEDA),
    Color(0xFFFFE1C4),
    Color(0xFFFFD6DA),
    Color(0xFFCBE8F5),
    Color(0xFFFFE9AD),
    Color(0xFFD6E4FB),
    Color(0xFFE6DCF8),
  ];

  /// The same for a word every time.
  Color get _paper =>
      _papers[wordId.codeUnits.fold(0, (sum, unit) => sum * 3 + unit) %
          _papers.length];

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.circular(size * 0.16),
        border: Border.all(color: context.colors.ink, width: 2),
      ),
      padding: EdgeInsets.all(size * 0.07),
      child: RepaintBoundary(
        child: CustomPaint(painter: _PicturePainter(wordId)),
      ),
    ),
  );
}

class _PicturePainter extends CustomPainter {
  const _PicturePainter(this.wordId);

  static const _ink = Color(0xFF26332B);

  final String wordId;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 80);
    for (final line in _drawings[wordId]!.split('\n')) {
      _draw(canvas, line.split(' '));
    }
  }

  static void _draw(Canvas canvas, List<String> words) {
    final kind = words.first;
    if (kind == 't') {
      return _clock(canvas, int.parse(words[1]), int.parse(words[2]));
    }
    final isLine = kind == 'l' || kind == 'i';
    final hex = words[isLine ? 2 : 1];
    final color = Color(int.parse(hex.length == 8 ? hex : 'ff$hex', radix: 16));
    if (kind == 'p') return _paint(canvas, color);
    final shape = _shape(words.sublist(isLine ? 3 : 2));
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (isLine) {
      final width = double.parse(words[1]);
      if (kind == 'i') {
        canvas.drawPath(
          shape,
          pen
            ..color = _ink
            ..strokeWidth = width + 5,
        );
      }
      canvas.drawPath(
        shape,
        pen
          ..color = color
          ..strokeWidth = width,
      );
      return;
    }
    canvas.drawPath(shape, Paint()..color = color);
    if (kind == 'o') {
      canvas.drawPath(
        shape,
        pen
          ..color = _ink
          ..strokeWidth = 3,
      );
    }
  }

  static Path _shape(List<String> words) {
    double at(int index) => double.parse(words[index]);
    return switch (words.first) {
      'C' =>
        Path()..addOval(
          Rect.fromCircle(center: Offset(at(1), at(2)), radius: at(3)),
        ),
      'E' =>
        Path()..addOval(
          Rect.fromCenter(
            center: Offset(at(1), at(2)),
            width: at(3) * 2,
            height: at(4) * 2,
          ),
        ),
      'R' =>
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(at(1), at(2), at(3), at(4)),
            Radius.circular(at(5)),
          ),
        ),
      _ => shapePath(words.join(' ')),
    };
  }

  static void _paint(Canvas canvas, Color color) {
    final hex = color.toARGB32().toRadixString(16).substring(2);
    const splash =
        'M22 20Q30 6 44 12Q62 8 66 24Q78 36 66 48Q68 64 52 62Q46 74 36 64'
        'Q18 70 16 52Q4 40 14 32Q12 22 22 20Z';
    _draw(canvas, ['o', hex, splash]);
    _draw(canvas, ['o', hex, 'C', '66', '65', '5']);
    _draw(canvas, ['l', '5', '80ffffff', 'M25 32Q27 23 36 21']);
  }

  static void _clock(Canvas canvas, int hour, int minute) {
    _draw(canvas, ['o', '2f9d5a', 'C', '40', '40', '34']);
    _draw(canvas, ['o', 'fffaf0', 'C', '40', '40', '27']);
    const center = Offset(40, 40);
    Offset hand(double turn, double length) =>
        center + Offset.fromDirection((turn - 0.25) * 2 * math.pi, length);
    final pen = Paint()
      ..color = _ink
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      canvas.drawLine(
        hand(i / 12, i % 3 == 0 ? 19 : 21.5),
        hand(i / 12, 23),
        pen..strokeWidth = i % 3 == 0 ? 3 : 2,
      );
    }
    canvas
      ..drawLine(
        center,
        hand((hour + minute / 60) / 12, 11),
        pen..strokeWidth = 5,
      )
      ..drawLine(center, hand(minute / 60, 18), pen..strokeWidth = 3)
      ..drawCircle(center, 3, Paint()..color = const Color(0xFFE2473F));
  }

  @override
  bool shouldRepaint(_PicturePainter old) => old.wordId != wordId;
}
