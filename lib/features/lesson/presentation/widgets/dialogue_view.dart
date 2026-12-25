import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../audio/data/audio_providers.dart';
import '../../../audio/domain/speech_player.dart';
import '../../../learn/domain/course.dart';
import '../../../learn/presentation/widgets/point_card.dart';

/// A whole conversation as chat bubbles, which can be played from start to
/// end. The learner's own lines are on the right.
class DialogueView extends ConsumerStatefulWidget {
  const DialogueView({required this.dialogue, super.key});

  final Dialogue dialogue;

  @override
  ConsumerState<DialogueView> createState() => _DialogueViewState();
}

class _DialogueViewState extends ConsumerState<DialogueView> {
  /// The line being said, or null while nothing plays.
  int? _playing;

  /// Goes up whenever playing starts or stops, which ends an older loop.
  int _run = 0;
  late final SpeechPlayer _speech;

  @override
  void initState() {
    super.initState();
    // Fetched now because dispose may no longer use ref.
    _speech = ref.read(speechPlayerProvider);
  }

  @override
  void dispose() {
    // The loop below ends before its next line, as this is not mounted.
    _speech.stop();
    super.dispose();
  }

  Future<void> _playAll({bool slowly = false}) async {
    final run = ++_run;
    for (final (index, line) in widget.dialogue.lines.indexed) {
      setState(() => _playing = index);
      final wasSaid = await _speech
          .speak(line.sentence.text.japanese, slowly: slowly)
          .timeout(Duration(seconds: slowly ? 30 : 15), onTimeout: () => true);
      // Stopped, or the page was left, while the line was being said.
      if (!mounted || run != _run) return;
      // The learner listens to something else instead.
      if (!wasSaid) break;
    }
    setState(() => _playing = null);
  }

  void _stop() {
    _run++;
    setState(() => _playing = null);
    _speech.stop();
  }

  @override
  Widget build(BuildContext context) {
    final dialogue = widget.dialogue;
    final coverage = ref.watch(activeSpeechProvider).value;
    final canPlay =
        coverage != null &&
        dialogue.lines.every(
          (line) => coverage.canSay(line.sentence.text.japanese),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(dialogue.scene, style: context.text.bodyLarge),
        if (canPlay) ...[
          const SizedBox(height: Space.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: Space.sm,
              runSpacing: Space.xs,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _playing == null ? _playAll : _stop,
                  icon: Icon(
                    _playing == null
                        ? Icons.play_arrow_rounded
                        : Icons.stop_rounded,
                  ),
                  label: Text(
                    _playing == null ? 'Play the conversation' : 'Stop',
                  ),
                ),
                if (_playing == null)
                  TextButton.icon(
                    onPressed: () => _playAll(slowly: true),
                    icon: const Icon(Icons.slow_motion_video_rounded),
                    label: const Text('Play slowly'),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: Space.lg),
        for (final (index, line) in dialogue.lines.indexed)
          _Bubble(
            line: line,
            speaker: line.isLearner ? 'You' : dialogue.partner,
            isPlaying: index == _playing,
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.line,
    required this.speaker,
    required this.isPlaying,
  });

  final DialogueLine line;
  final String speaker;
  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isLearner = line.isLearner;
    const round = Radius.circular(Corner.card);
    const sharp = Radius.circular(4);
    return Padding(
      padding: EdgeInsets.only(
        bottom: Space.md,
        left: isLearner ? Space.xxl : 0,
        right: isLearner ? 0 : Space.xxl,
      ),
      child: Column(
        crossAxisAlignment: isLearner
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            speaker,
            style: context.text.labelMedium?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: Space.xs),
          AnimatedContainer(
            duration: context.motion(Motion.transition),
            padding: const EdgeInsets.all(Space.md),
            decoration: BoxDecoration(
              color: isLearner ? colors.primarySoft : colors.surface,
              border: Border.all(
                color: isPlaying ? colors.accent : colors.line,
                width: 2,
              ),
              borderRadius: BorderRadius.only(
                topLeft: isLearner ? round : sharp,
                topRight: isLearner ? sharp : round,
                bottomLeft: round,
                bottomRight: round,
              ),
            ),
            child: SentenceText(sentence: line.sentence.text),
          ),
        ],
      ),
    );
  }
}
