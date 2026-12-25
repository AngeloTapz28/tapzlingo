import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../design/app_colors.dart';
import '../design/tokens.dart';

/// A box with a pen line and a solid shadow, as in a comic.
BoxDecoration comicBox(
  BuildContext context, {
  double radius = Corner.card,
  double depth = 5,
  Color? color,
  Gradient? gradient,
}) => BoxDecoration(
  color: gradient == null ? color ?? context.colors.surface : null,
  gradient: gradient,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: context.colors.ink, width: Comic.line),
  boxShadow: [BoxShadow(color: context.colors.ink, offset: Offset(0, depth))],
);

abstract final class Comic {
  static const line = 2.5;

  /// A thick edge around letters, so that they stand out on any picture.
  /// Drawn as shadows, so the text is still there only once.
  static List<Shadow> outline(Color color, [double width = 3.5]) => [
    for (var i = 0; i < 16; i++)
      Shadow(
        color: color,
        offset: Offset.fromDirection(i * math.pi / 8, width),
      ),
  ];
}

/// A tile that is pushed down when it is pressed. Flat without [onTap].
class ComicTile extends StatefulWidget {
  const ComicTile({
    required this.onTap,
    required this.child,
    this.color,
    this.radius = Corner.control + 2,
    this.depth = 5,
    this.isRaised = true,
    super.key,
  });

  final VoidCallback? onTap;
  final Color? color;
  final double radius;
  final double depth;

  /// False for a tile that has been used, or cannot be.
  final bool isRaised;
  final Widget child;

  @override
  State<ComicTile> createState() => _ComicTileState();
}

class _ComicTileState extends State<ComicTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final corners = BorderRadius.circular(widget.radius);
    final isRaised = widget.isRaised;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: [
          if (isRaised)
            BoxShadow(color: colors.ink, offset: Offset(0, widget.depth)),
        ],
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _isPressed && isRaised ? widget.depth : 0),
        duration: context.motion(Motion.press),
        builder: (_, sink, child) =>
            Transform.translate(offset: Offset(0, sink), child: child),
        child: Material(
          color: widget.color ?? colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: corners,
            side: BorderSide(
              color: isRaised ? colors.ink : colors.line,
              width: Comic.line,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (isPressed) =>
                setState(() => _isPressed = isPressed),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// A star-shaped cloud for a sound, such as ピンポン！
class BurstPainter extends CustomPainter {
  const BurstPainter({required this.fill, required this.ink});

  final Color fill;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    const spikes = 14;
    final center = size.center(Offset.zero);
    final path = Path();
    for (var i = 0; i < spikes * 2; i++) {
      final reach = i.isEven ? (i % 4 == 0 ? 1.0 : 0.92) : 0.74;
      final angle = i * math.pi / spikes;
      final x = center.dx + math.cos(angle) * size.width / 2 * reach;
      final y = center.dy + math.sin(angle) * size.height / 2 * reach;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();
    canvas
      ..drawPath(path.shift(const Offset(0, 4)), Paint()..color = ink)
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(
        path,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = Comic.line,
      );
  }

  @override
  bool shouldRepaint(BurstPainter old) => old.fill != fill || old.ink != ink;
}

/// Paper bits that fly up once from the middle and fall. Leaves nothing behind,
/// and does not start at all with reduced motion.
class Confetti extends StatelessWidget {
  const Confetti({this.count = 28, super.key});

  final int count;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: context.motion(Motion.reward * 2),
      builder: (_, value, _) => CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(value, count),
      ),
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter(this.value, this.count);

  static const _colors = [
    Color(0xFFFFD66B),
    Color(0xFFFF8FAB),
    Color(0xFF5CCB86),
    Color(0xFFF08A3C),
    Color(0xFF54B3D9),
  ];

  final double value;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    if (value <= 0 || value >= 1) return;
    final random = math.Random(7);
    final flown = Curves.easeOut.transform(value);
    final reach = math.min(size.width / 2, 260.0);
    for (var i = 0; i < count; i++) {
      final angle = -math.pi * random.nextDouble();
      final distance = reach * (0.35 + 0.65 * random.nextDouble());
      final turn = random.nextDouble() * 9;
      canvas
        ..save()
        ..translate(
          size.width / 2 + math.cos(angle) * distance * flown,
          size.height * 0.62 +
              math.sin(angle) * distance * flown +
              170 * value * value,
        )
        ..rotate(turn * value)
        ..drawRect(
          const Rect.fromLTWH(-5, -3.5, 10, 7),
          Paint()
            ..color = _colors[i % _colors.length].withValues(
              alpha: math.min(1, (1 - value) * 3),
            ),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.value != value;
}
