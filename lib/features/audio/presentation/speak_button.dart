import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../data/audio_providers.dart';

/// Says [japanese] aloud, with a second button that says it slowly when it has
/// more than one sound. Shows nothing if that is not possible.
class SpeakButton extends ConsumerWidget {
  const SpeakButton({
    required this.japanese,
    this.label = 'Listen',
    this.canSlow = true,
    this.direction = Axis.horizontal,
    super.key,
  });

  final String japanese;

  /// What is heard, for tooltips and screen readers.
  final String label;
  final bool canSlow;

  /// Vertical leaves more width for a sentence beside the buttons.
  final Axis direction;

  /// Small characters such as ゃ belong to the sound before them.
  static final _small = RegExp('[ゃゅょャュョ]');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coverage = ref.watch(activeSpeechProvider).value;
    if (coverage == null || !coverage.canSay(japanese)) {
      return const SizedBox.shrink();
    }
    final player = ref.read(speechPlayerProvider);
    final listen = IconButton.filledTonal(
      tooltip: '$label (${coverage.describe(japanese)})',
      iconSize: 24,
      onPressed: () => player.speak(japanese),
      icon: const Icon(Icons.volume_up_rounded),
    );
    if (!canSlow || japanese.replaceAll(_small, '').length < 2) return listen;
    return Flex(
      direction: direction,
      mainAxisSize: MainAxisSize.min,
      children: [
        listen,
        IconButton(
          tooltip: '$label slowly',
          iconSize: 24,
          color: context.colors.primary,
          onPressed: () => player.speak(japanese, slowly: true),
          icon: const Icon(Icons.slow_motion_video_rounded),
        ),
      ],
    );
  }
}
