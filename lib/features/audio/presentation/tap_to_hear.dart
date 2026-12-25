import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/tokens.dart';
import '../../../core/widgets/comic.dart';
import '../data/audio_providers.dart';

/// Says [japanese] aloud, or does nothing if that is not possible.
void sayIfPossible(WidgetRef ref, String? japanese) {
  if (japanese == null) return;
  if (ref.read(activeSpeechProvider).value?.canSay(japanese) ?? false) {
    ref.read(speechPlayerProvider).speak(japanese);
  }
}

/// Says [japanese] when the text inside is tapped.
///
/// Screen readers and keyboards are not told about it, so anything that has no
/// other way to be heard, such as a SpeakButton, should be a [HearableTile].
class TapToHear extends ConsumerWidget {
  const TapToHear({required this.japanese, required this.child, super.key});

  /// Null when there is nothing to hear.
  final String? japanese;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final japanese = this.japanese;
    final coverage = ref.watch(activeSpeechProvider).value;
    if (japanese == null || !(coverage?.canSay(japanese) ?? false)) {
      return child;
    }
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () => ref.read(speechPlayerProvider).speak(japanese),
        child: child,
      ),
    );
  }
}

/// A small tile showing one character or word, which is said when pressed.
class HearableTile extends ConsumerWidget {
  const HearableTile({
    required this.japanese,
    required this.label,
    required this.color,
    required this.child,
    this.radius = Corner.control,
    super.key,
  });

  final String japanese;

  /// What screen readers say in place of the contents.
  final String label;
  final Color color;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coverage = ref.watch(activeSpeechProvider).value;
    final onTap = coverage?.canSay(japanese) ?? false
        ? () {
            ref.read(speechPlayerProvider).speak(japanese);
          }
        : null;
    return Semantics(
      container: true,
      button: onTap != null,
      label: label,
      onTapHint: onTap == null ? null : 'listen',
      onTap: onTap,
      excludeSemantics: true,
      child: ComicTile(
        color: color,
        radius: radius,
        depth: 4,
        onTap: onTap,
        child: child,
      ),
    );
  }
}
