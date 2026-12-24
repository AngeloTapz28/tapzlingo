import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/tokens.dart';
import '../domain/stroke.dart';
import 'stroke_painter.dart';

/// Shows how a character is written. Plays once, and again when tapped.
class StrokeOrderView extends StatefulWidget {
  const StrokeOrderView({required this.strokes, this.size = 132, super.key});

  final List<Stroke> strokes;
  final double size;

  @override
  State<StrokeOrderView> createState() => _StrokeOrderViewState();
}

class _StrokeOrderViewState extends State<StrokeOrderView>
    with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 450 * widget.strokes.length),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _play();
  }

  /// With reduced motion, the finished character and its numbers say enough.
  void _play() => MediaQuery.disableAnimationsOf(context)
      ? _progress.value = 1
      : _progress.forward(from: 0);

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final count = widget.strokes.length;
    return Semantics(
      button: true,
      label: 'Stroke order, ${count == 1 ? '1 stroke' : '$count strokes'}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Corner.control),
        onTap: _play,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: BorderRadius.circular(Corner.control),
                border: Border.all(color: colors.line),
              ),
              child: AnimatedBuilder(
                animation: _progress,
                builder: (context, _) => CustomPaint(
                  painter: StrokePainter(
                    guide: colors.line,
                    layers: [
                      (widget.strokes, colors.line, 1),
                      (widget.strokes, colors.text, _progress.value),
                    ],
                    numbers: context.text.labelSmall?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: Space.xs,
                children: [
                  Icon(Icons.replay_rounded, size: 16, color: colors.textMuted),
                  Flexible(
                    child: Text(
                      count == 1 ? '1 stroke' : '$count strokes',
                      style: context.text.labelMedium?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
