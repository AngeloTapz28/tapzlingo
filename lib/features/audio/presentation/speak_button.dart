import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/audio_providers.dart';

/// Says [japanese] aloud. Shows nothing if that is not possible.
class SpeakButton extends ConsumerWidget {
  const SpeakButton({required this.japanese, this.label = 'Listen', super.key});

  final String japanese;

  /// What is heard, for tooltips and screen readers.
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coverage = ref.watch(activeSpeechProvider).value;
    if (coverage == null || !coverage.canSay(japanese)) {
      return const SizedBox.shrink();
    }
    return IconButton.filledTonal(
      tooltip: '$label (${coverage.describe(japanese)})',
      iconSize: 24,
      onPressed: () => ref.read(speechPlayerProvider).speak(japanese),
      icon: const Icon(Icons.volume_up_rounded),
    );
  }
}
