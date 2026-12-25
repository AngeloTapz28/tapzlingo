import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../audio/presentation/speak_button.dart';
import '../../../audio/presentation/tap_to_hear.dart';
import '../../../learn/presentation/pictures/word_picture.dart';
import '../../../learn/presentation/widgets/kanji_card.dart';
import '../../../profile/data/drift_learner_repository.dart';
import '../../../writing/presentation/stroke_order_view.dart';
import '../../domain/exercise.dart';

class IntroductionView extends StatelessWidget {
  const IntroductionView({required this.step, super.key});

  final Introduction step;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        step.isCharacter ? 'New character' : 'New word',
        style: context.text.headlineSmall,
      ),
      const SizedBox(height: Space.lg),
      ItemCard(step: step),
    ],
  );
}

/// Everything about one character or word. Also the back of a flashcard.
class ItemCard extends ConsumerWidget {
  const ItemCard({required this.step, super.key});

  final Introduction step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readings = [
      ?step.reading,
      if (ref.watch(showRomajiProvider) || step.teachesReading) ?step.romaji,
    ].join('  ');
    final muted = context.text.bodyLarge?.copyWith(
      color: context.colors.textMuted,
    );
    return AppCard(
      padding: const EdgeInsets.all(Space.xl),
      child: Column(
        children: [
          if (hasPicture(step.word)) ...[
            WordPicture(step.word!, size: 132),
            const SizedBox(height: Space.md),
          ],
          TapToHear(
            japanese: step.speech,
            child: Text(
              step.japanese,
              textAlign: TextAlign.center,
              style: AppType.japanese(
                step.isCharacter
                    ? 108
                    : step.japanese.length > 8
                    ? 28
                    : 44,
              ),
            ),
          ),
          if (readings.isNotEmpty)
            Text(readings, textAlign: TextAlign.center, style: muted),
          const SizedBox(height: Space.sm),
          Text(
            step.meaning,
            textAlign: TextAlign.center,
            style: context.text.headlineMedium?.copyWith(
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: Space.sm),
          SpeakButton(japanese: step.speech),
          if (step.strokes case final strokes?) ...[
            const SizedBox(height: Space.md),
            StrokeOrderView(strokes: strokes),
          ],
          if (step.words.isNotEmpty) ...[
            const Divider(height: Space.xxl),
            KanjiWords(words: step.words),
          ],
          if (step.exampleJapanese != null) ...[
            const Divider(height: Space.xxl),
            TapToHear(
              japanese: step.exampleJapanese,
              child: Text(
                step.exampleJapanese!,
                textAlign: TextAlign.center,
                style: AppType.japanese(20),
              ),
            ),
            const SizedBox(height: Space.xs),
            if (step.exampleReading case final reading?)
              Text(
                reading,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium,
              ),
            Text(
              step.exampleEnglish!,
              textAlign: TextAlign.center,
              style: muted,
            ),
            const SizedBox(height: Space.sm),
            SpeakButton(
              japanese: step.exampleJapanese!,
              label: 'Listen to the sentence',
            ),
          ],
        ],
      ),
    );
  }
}
