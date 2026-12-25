import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/ink_drawing.dart';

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

/// Only the drawing, without a card around it.
class WordDrawing extends StatelessWidget {
  const WordDrawing(this.wordId, {required this.size, super.key});

  final String wordId;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _PicturePainter(wordId),
    ),
  );
}

class _PicturePainter extends CustomPainter {
  const _PicturePainter(this.wordId);

  final String wordId;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 80);
    drawInk(canvas, _drawings[wordId]!);
  }

  @override
  bool shouldRepaint(_PicturePainter old) => old.wordId != wordId;
}
