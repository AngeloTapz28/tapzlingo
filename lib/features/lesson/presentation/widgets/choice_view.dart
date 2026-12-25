import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../audio/data/audio_providers.dart';
import '../../../audio/presentation/tap_to_hear.dart';
import '../../../learn/presentation/pictures/word_picture.dart';
import '../../domain/exercise.dart';
import 'answer_tile.dart';
import 'prompt.dart';

class ChoiceView extends ConsumerWidget {
  const ChoiceView({
    required this.exercise,
    required this.selected,
    required this.isGraded,
    required this.onSelect,
    required this.onSkipListening,
    super.key,
  });

  final ChoiceExercise exercise;
  final int? selected;
  final bool isGraded;
  final ValueChanged<int> onSelect;

  /// Null when listening is the whole point.
  final VoidCallback? onSkipListening;

  TileLook _look(int index) {
    if (!isGraded) {
      return index == selected ? TileLook.selected : TileLook.idle;
    }
    if (index == exercise.answer) return TileLook.correct;
    return index == selected ? TileLook.wrong : TileLook.idle;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showNumbers = ScreenSize.of(context) != ScreenSize.compact;
    // Single characters get large square-ish cards, words get rows.
    final characters = exercise.choices.every(
      (choice) => isOneCharacter(choice.label),
    );
    final pictures = exercise.choices.every(
      (choice) => hasPicture(choice.word),
    );
    Widget tile(int index) => AnswerTile(
      label: exercise.choices[index].label,
      reading: exercise.choices[index].reading,
      picture: pictures ? exercise.choices[index].word : null,
      look: _look(index),
      number: showNumbers ? index + 1 : null,
      fontSize: characters ? 52 : 18,
      onTap: isGraded
          ? null
          : () {
              onSelect(index);
              sayIfPossible(ref, exercise.choices[index].speech);
            },
    );
    final count = exercise.choices.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (exercise.prompt case final prompt?)
          Prompt(
            text: prompt,
            hint: exercise.hint,
            speech: exercise.promptSpeech,
            picture: hasPicture(exercise.promptWord)
                ? exercise.promptWord
                : null,
          )
        else
          _ListenPrompt(
            speech: exercise.speech!,
            canSkip: onSkipListening != null,
            onSkip: isGraded ? null : onSkipListening,
          ),
        const SizedBox(height: Space.sm),
        if (characters || pictures)
          for (var i = 0; i < count; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.md,
                  children: [
                    for (var j = i; j < i + 2; j++)
                      Expanded(
                        child: j < count ? tile(j) : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
            )
        else
          for (var i = 0; i < count; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: tile(i),
            ),
      ],
    );
  }
}

class _ListenPrompt extends ConsumerStatefulWidget {
  const _ListenPrompt({
    required this.speech,
    required this.canSkip,
    required this.onSkip,
  });

  final String speech;
  final bool canSkip;
  final VoidCallback? onSkip;

  @override
  ConsumerState<_ListenPrompt> createState() => _ListenPromptState();
}

class _ListenPromptState extends ConsumerState<_ListenPrompt> {
  @override
  void initState() {
    super.initState();
    _play();
  }

  void _play({bool slowly = false}) =>
      ref.read(speechPlayerProvider).speak(widget.speech, slowly: slowly);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.lg),
    child: Column(
      children: [
        IconButton.filled(
          tooltip: 'Play again',
          iconSize: 56,
          padding: const EdgeInsets.all(Space.xl),
          onPressed: _play,
          icon: const Icon(Icons.volume_up_rounded),
        ),
        const SizedBox(height: Space.sm),
        Text(
          ref.watch(activeSpeechProvider).value?.describe(widget.speech) ?? '',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        TextButton.icon(
          onPressed: () => _play(slowly: true),
          icon: const Icon(Icons.slow_motion_video_rounded),
          label: const Text('Play slowly'),
        ),
        if (widget.canSkip)
          TextButton(
            onPressed: widget.onSkip,
            child: const Text('I can\'t listen now'),
          ),
      ],
    ),
  );
}
