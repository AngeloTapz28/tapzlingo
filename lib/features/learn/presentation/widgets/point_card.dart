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

/// Explains a grammar point, or a mark such as っ: its pattern, how it works
/// and, for grammar, two examples.
class PointCard extends StatelessWidget {
  const PointCard({required this.point, this.examples = 2, super.key});

  final TeachingPoint point;
  final int examples;

  List<GrammarSentence> get _sentences => switch (point) {
    GrammarPoint(:final sentences) => sentences,
    _ => const [],
  };

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(Space.lg),
          decoration: BoxDecoration(
            color: context.colors.yolkSoft,
            borderRadius: BorderRadius.circular(Corner.control),
          ),
          child: Column(
            children: [
              Text(
                point.pattern,
                textAlign: TextAlign.center,
                style: AppType.japanese(24),
              ),
              Text(
                point.meaning,
                textAlign: TextAlign.center,
                style: context.text.bodyLarge,
              ),
            ],
          ),
        ),
        for (final paragraph in point.explanation.split('\n')) ...[
          const SizedBox(height: Space.md),
          Text(paragraph, style: context.text.bodyLarge),
        ],
        for (final sentence in _sentences.take(examples)) ...[
          const Divider(height: Space.xl),
          SentenceText(sentence: sentence.text),
        ],
      ],
    ),
  );
}

/// A sentence with its reading, meaning and sound.
class SentenceText extends ConsumerWidget {
  const SentenceText({required this.sentence, super.key});

  final Example sentence;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.textMuted,
    );
    return Row(
      children: [
        Expanded(
          child: TapToHear(
            japanese: sentence.japanese,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sentence.japanese, style: AppType.japanese(20)),
                const SizedBox(height: Space.xs),
                if (sentence.needsReading)
                  Text(sentence.reading, style: context.text.bodyMedium),
                if (ref.watch(showRomajiProvider))
                  Text(sentence.romaji, style: muted),
                Text(sentence.english, style: context.text.titleSmall),
              ],
            ),
          ),
        ),
        SpeakButton(
          japanese: sentence.japanese,
          label: 'Listen to the sentence',
          direction: Axis.vertical,
        ),
      ],
    );
  }
}
