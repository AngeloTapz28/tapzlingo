import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../audio/presentation/speak_button.dart';
import '../../../audio/presentation/tap_to_hear.dart';
import '../../../profile/data/drift_learner_repository.dart';
import '../../domain/course.dart';
import '../pictures/word_picture.dart';

class WordCard extends ConsumerWidget {
  const WordCard({required this.word, super.key});

  final Word word;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showRomaji = ref.watch(showRomajiProvider);
    final colors = context.colors;
    final muted = context.text.bodyMedium?.copyWith(color: colors.textMuted);
    final example = word.example;
    return AppCard(
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasPicture(word.id)) ...[
                TapToHear(
                  japanese: word.speech,
                  child: WordPicture(word.id, size: 72),
                ),
                const SizedBox(width: Space.md),
              ],
              Expanded(
                child: TapToHear(
                  japanese: word.speech,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final japanese = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(word.japanese, style: AppType.japanese(26)),
                          const SizedBox(height: Space.xs),
                          if (word.needsReading)
                            Text(word.reading, style: context.text.bodyMedium),
                          if (showRomaji) Text(word.romaji, style: muted),
                        ],
                      );
                      final english = Text(
                        word.english,
                        style: context.text.titleMedium,
                      );
                      // Side by side only when long greetings still fit on one line.
                      if (constraints.maxWidth < 480) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            japanese,
                            const SizedBox(height: 2),
                            english,
                          ],
                        );
                      }
                      return Row(
                        spacing: Space.lg,
                        children: [
                          Expanded(flex: 3, child: japanese),
                          Expanded(flex: 2, child: english),
                        ],
                      );
                    },
                  ),
                ),
              ),
              SpeakButton(japanese: word.speech, label: 'Listen to the word'),
            ],
          ),
          if (example != null) ...[
            const SizedBox(height: Space.md),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: BorderRadius.circular(Corner.control),
              ),
              child: Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Row(
                  children: [
                    Expanded(
                      child: TapToHear(
                        japanese: example.japanese,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(example.japanese, style: AppType.japanese(17)),
                            const SizedBox(height: Space.xs),
                            if (example.needsReading)
                              Text(
                                example.reading,
                                style: context.text.bodyMedium,
                              ),
                            if (showRomaji) Text(example.romaji, style: muted),
                            Text(
                              example.english,
                              style: context.text.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SpeakButton(
                      japanese: example.japanese,
                      label: 'Listen to the sentence',
                      direction: Axis.vertical,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
