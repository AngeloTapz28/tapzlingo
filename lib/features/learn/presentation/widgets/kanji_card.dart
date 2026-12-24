import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../audio/presentation/speak_button.dart';
import '../../../audio/presentation/tap_to_hear.dart';
import '../../../profile/data/drift_learner_repository.dart';
import '../../../writing/data/stroke_repository.dart';
import '../../../writing/presentation/stroke_order_view.dart';
import '../../domain/course.dart';

/// Everything about one kanji: meaning, readings, words and stroke order.
class KanjiCard extends ConsumerWidget {
  const KanjiCard({required this.kanji, super.key});

  final Kanji kanji;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strokes = ref.watch(strokeBookProvider).value?[kanji.character];
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.textMuted,
    );
    final facts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TapToHear(
          // As in its lesson: a character alone has many readings.
          japanese: kanji.words.first.speech,
          child: Text(kanji.character, style: AppType.japanese(56)),
        ),
        Text(kanji.meaning, style: context.text.titleLarge),
        if (kanji.on.isNotEmpty)
          Text('On: ${kanji.on.join('、')}', style: context.text.bodyLarge),
        if (kanji.kun.isNotEmpty)
          Text('Kun: ${kanji.kun.join('、')}', style: context.text.bodyLarge),
        Text('JLPT ${kanji.level}', style: muted),
      ],
    );
    return AppCard(
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.md,
            runSpacing: Space.md,
            children: [
              facts,
              if (strokes != null) StrokeOrderView(strokes: strokes),
            ],
          ),
          const Divider(height: Space.xl),
          KanjiWords(words: kanji.words),
        ],
      ),
    );
  }
}

/// Words that use a kanji, each with its reading, meaning and sound.
class KanjiWords extends ConsumerWidget {
  const KanjiWords({required this.words, super.key});

  final List<KanjiWord> words;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showRomaji = ref.watch(showRomajiProvider);
    return Column(
      spacing: Space.sm,
      children: [
        for (final word in words)
          Row(
            children: [
              Expanded(
                child: TapToHear(
                  japanese: word.speech,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(word.japanese, style: AppType.japanese(20)),
                      Text(
                        [word.reading, if (showRomaji) word.romaji].join('  '),
                        style: context.text.bodyMedium,
                      ),
                      Text(word.english, style: context.text.titleSmall),
                    ],
                  ),
                ),
              ),
              SpeakButton(japanese: word.speech, label: 'Listen to the word'),
            ],
          ),
      ],
    );
  }
}
