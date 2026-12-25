import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/ink_drawing.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/comic.dart';
import '../../../../core/widgets/teacher.dart';
import '../../../audio/presentation/speak_button.dart';
import '../../../audio/presentation/tap_to_hear.dart';
import '../../../learn/presentation/pictures/word_picture.dart';
import '../../../learn/presentation/places/backdrop.dart';
import '../../../learn/presentation/places/place.dart';
import '../../../profile/data/drift_learner_repository.dart';
import '../../domain/story.dart';

/// One picture of the comic. It grows with its text, so nothing is cut off
/// when the letters are large.
class StoryPanelView extends StatelessWidget {
  const StoryPanelView({
    required this.panel,
    required this.showEnglish,
    super.key,
  });

  final StoryPanel panel;
  final bool showEnglish;

  static const _stage = 150.0;

  @override
  Widget build(BuildContext context) => Container(
    decoration: comicBox(context, radius: Corner.card),
    foregroundDecoration: BoxDecoration(
      borderRadius: BorderRadius.circular(Corner.card),
      border: Border.all(color: context.colors.ink, width: Comic.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        Positioned.fill(child: PlaceView(scenery: panel.scenery)),
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                Space.md,
                Space.md,
                0,
              ),
              child: _Bubble(
                panel: panel,
                showEnglish: showEnglish,
                tail: panel.actors[panel.speaker].x,
              ),
            ),
            SizedBox(
              height: _stage,
              child: LayoutBuilder(
                builder: (context, constraints) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final actor in panel.actors)
                      Positioned(
                        left: actor.x * constraints.maxWidth - actor.size / 2,
                        bottom: actor.who == StoryActor.teacher ? -10 : 8,
                        child: StoryActorView(actor: actor),
                      ),
                    if (panel.sound case final sound?)
                      Positioned(
                        // The station has its sign on the right.
                        left: panel.scenery.place == Place.seaside
                            ? Space.sm
                            : null,
                        right: panel.scenery.place == Place.seaside
                            ? null
                            : Space.sm,
                        top: Space.sm,
                        child: _Sound(sound),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class StoryActorView extends StatelessWidget {
  const StoryActorView({required this.actor, super.key});

  final StoryActor actor;

  /// Drawn as a head only, so the story gives them a school uniform.
  static const _classmates = {'inu', 'neko', 'kuma', 'saru', 'usagi'};

  @override
  Widget build(BuildContext context) {
    final size = actor.size;
    if (actor.who == StoryActor.teacher) {
      return Teacher(width: size, mood: actor.mood, prop: actor.prop);
    }
    if (!_classmates.contains(actor.who)) {
      return WordDrawing(actor.who, size: size);
    }
    return SizedBox(
      width: size,
      height: size * 1.26,
      child: Stack(
        children: [
          Positioned(
            bottom: -8,
            child: CustomPaint(
              size: Size(size, size * 0.5),
              painter: const _UniformPainter(),
            ),
          ),
          WordDrawing(actor.who, size: size),
        ],
      ),
    );
  }
}

class _UniformPainter extends CustomPainter {
  const _UniformPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 80);
    drawInk(canvas, '''
o 34507f M12 46Q10 14 28 9H52Q70 14 68 46Z
o ffffff M28 8L40 28L52 8Z
o e2473f M36 18H44L47 34L40 40L33 34Z''');
  }

  @override
  bool shouldRepaint(_UniformPainter old) => false;
}

class _Sound extends StatelessWidget {
  const _Sound(this.word);

  final String word;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      angle: 0.12,
      child: Text(
        word,
        textScaler: TextScaler.noScaling,
        style: AppType.japanese(
          23,
          color: const Color(0xFFE2473F),
        ).copyWith(shadows: Comic.outline(Colors.white, 3)),
      ),
    ),
  );
}

class _Bubble extends ConsumerWidget {
  const _Bubble({
    required this.panel,
    required this.showEnglish,
    required this.tail,
  });

  final StoryPanel panel;
  final bool showEnglish;

  /// Where the speaker is, from 0 to 1.
  final double tail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final line = panel.line;
    final colors = context.colors;
    final muted = context.text.bodyMedium?.copyWith(color: colors.textMuted);
    return CustomPaint(
      painter: _BubblePainter(
        fill: colors.surface,
        ink: colors.ink,
        tail: tail,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          Space.sm,
          Space.sm,
          Space.sm + _BubblePainter.tailHeight,
        ),
        child: Row(
          children: [
            Expanded(
              child: TapToHear(
                japanese: line.japanese,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.japanese, style: AppType.japanese(21)),
                    if (line.needsReading)
                      Text(line.reading, style: context.text.bodyMedium),
                    if (ref.watch(showRomajiProvider))
                      Text(line.romaji, style: muted),
                    if (showEnglish)
                      Text(line.english, style: context.text.titleSmall),
                  ],
                ),
              ),
            ),
            SpeakButton(
              japanese: line.japanese,
              label: 'Listen to the sentence',
              direction: Axis.vertical,
            ),
          ],
        ),
      ),
    );
  }
}

/// A speech bubble whose tail points down at the speaker.
class _BubblePainter extends CustomPainter {
  const _BubblePainter({
    required this.fill,
    required this.ink,
    required this.tail,
  });

  static const tailHeight = 16.0;

  final Color fill;
  final Color ink;
  final double tail;

  @override
  void paint(Canvas canvas, Size size) {
    final bottom = size.height - tailHeight;
    final x = (size.width * tail).clamp(44.0, size.width - 44);
    final path = Path.combine(
      PathOperation.union,
      Path()..addRRect(
        RRect.fromLTRBR(
          0,
          0,
          size.width,
          bottom,
          const Radius.circular(Corner.card),
        ),
      ),
      Path()
        ..moveTo(x - 14, bottom - 2)
        ..lineTo(x, size.height)
        ..lineTo(x + 10, bottom - 2)
        ..close(),
    );
    canvas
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
  bool shouldRepaint(_BubblePainter old) =>
      old.fill != fill || old.ink != ink || old.tail != tail;
}
