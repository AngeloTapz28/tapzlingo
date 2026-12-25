import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../audio/presentation/tap_to_hear.dart';
import '../../domain/exercise.dart';
import '../../domain/sentence_order.dart';
import 'answer_tile.dart';
import 'prompt.dart';

class TileView extends ConsumerWidget {
  const TileView({
    required this.exercise,
    required this.chosen,
    required this.isGraded,
    required this.onChanged,
    super.key,
  });

  final TileExercise exercise;

  /// Indexes into the exercise's tiles, in the order placed.
  final List<int> chosen;
  final bool isGraded;
  final ValueChanged<List<int>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Prompt(
          text: exercise.prompt,
          hint: exercise.hint,
          speech: exercise.promptSpeech,
        ),
        Semantics(
          label: 'Your answer',
          container: true,
          explicitChildNodes: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: 84),
            padding: const EdgeInsets.all(Space.md),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.7),
              border: Border.all(color: colors.ink, width: 2),
              borderRadius: BorderRadius.circular(Corner.card),
            ),
            child: chosen.isEmpty
                ? Center(
                    child: Text(
                      'Tap the words in order',
                      style: context.text.bodyMedium?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  )
                : Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.sm,
                    children: [
                      for (final index in chosen)
                        AnswerTile(
                          label: exercise.tiles[index],
                          look: TileLook.selected,
                          expand: false,
                          onTap: isGraded
                              ? null
                              : () => onChanged([
                                  for (final other in chosen)
                                    if (other != index) other,
                                ]),
                        ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: Space.xl),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final (index, label) in exercise.tiles.indexed)
              // A used tile leaves its gap, so the others stay put.
              Visibility(
                visible: !chosen.contains(index),
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: AnswerTile(
                  label: label,
                  look: TileLook.idle,
                  expand: false,
                  onTap: isGraded || chosen.contains(index)
                      ? null
                      : () {
                          onChanged([...chosen, index]);
                          if (exercise.tilesSpeak) {
                            sayIfPossible(ref, saidAlone(label));
                          }
                        },
                ),
              ),
          ],
        ),
      ],
    );
  }
}
