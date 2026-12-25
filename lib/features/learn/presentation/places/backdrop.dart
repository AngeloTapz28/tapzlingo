import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import 'place.dart';
import 'place_painter.dart';
import 'while_visible.dart';

/// Quiet scenery behind a page.
class Backdrop extends StatelessWidget {
  const Backdrop({required this.scenery, required this.child, super.key});

  final Scenery scenery;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isNight = Theme.of(context).brightness == Brightness.dark;
    final paper = context.colors.background;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: BackdropPainter(
              scenery: scenery,
              isNight: isNight,
              paper: paper,
            ),
          ),
        ),
        // Its own layer, so that only a few petals are drawn again.
        IgnorePointer(
          child: RepaintBoundary(
            child: WhileVisible(
              loop: PlaceMotionPainter.loop,
              builder: (_, time) => CustomPaint(
                size: Size.infinite,
                painter: BackdropMotionPainter(
                  scenery: scenery,
                  isNight: isNight,
                  paper: paper,
                  time: time,
                ),
              ),
            ),
          ),
        ),
        RepaintBoundary(child: child),
      ],
    );
  }
}

/// A place as a small picture, with its ground near the bottom edge.
class PlaceView extends StatelessWidget {
  const PlaceView({required this.scenery, super.key});

  final Scenery scenery;

  static const _ground = 0.84;

  @override
  Widget build(BuildContext context) {
    final isNight = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: PlacePainter(
            scenery: scenery,
            isNight: isNight,
            rows: 0,
            rowHeight: 1,
            ground: _ground,
          ),
          child: RepaintBoundary(
            child: WhileVisible(
              loop: PlaceMotionPainter.loop,
              builder: (_, time) => CustomPaint(
                size: Size.infinite,
                painter: PlaceMotionPainter(
                  scenery: scenery,
                  isNight: isNight,
                  time: time,
                  ground: _ground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
