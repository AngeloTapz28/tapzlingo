import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/exercise.dart';
import 'answer_tile.dart';
import 'introduction_view.dart';

/// A card to flip, then swipe: right if it was known, left if not. Buttons
/// below the card do the same.
class FlashcardView extends StatefulWidget {
  const FlashcardView({
    required this.card,
    required this.isFlipped,
    required this.onFlip,
    required this.onRate,
    super.key,
  });

  final Flashcard card;
  final bool isFlipped;
  final VoidCallback onFlip;
  final ValueChanged<bool> onRate;

  @override
  State<FlashcardView> createState() => _FlashcardViewState();
}

class _FlashcardViewState extends State<FlashcardView> {
  static const _swipeDistance = 96.0;

  double _drag = 0;

  void _endDrag() {
    final drag = _drag;
    setState(() => _drag = 0);
    if (drag.abs() >= _swipeDistance) widget.onRate(drag > 0);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.lg),
    child: GestureDetector(
      onTap: widget.isFlipped ? null : widget.onFlip,
      onHorizontalDragUpdate: widget.isFlipped
          ? (details) => setState(() => _drag += details.delta.dx)
          : null,
      onHorizontalDragEnd: widget.isFlipped ? (_) => _endDrag() : null,
      onHorizontalDragCancel: () => setState(() => _drag = 0),
      child: Transform.translate(
        offset: Offset(_drag, 0),
        child: Transform.rotate(
          angle: _drag / 2400,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: widget.isFlipped ? 1 : 0),
            duration: context.motion(Motion.transition * 1.5),
            curve: Curves.easeInOut,
            builder: (context, turn, _) {
              final showsBack = turn > 0.5;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  // The back starts edge-on, so its text is never mirrored.
                  ..rotateY((showsBack ? turn - 1 : turn) * math.pi),
                child: showsBack
                    ? ItemCard(step: widget.card.introduction)
                    : _Front(japanese: widget.card.introduction.japanese),
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _Front extends StatelessWidget {
  const _Front({required this.japanese});

  final String japanese;

  @override
  Widget build(BuildContext context) => AppCard(
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 280),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            japanese,
            textAlign: TextAlign.center,
            style: AppType.japanese(
              isOneCharacter(japanese)
                  ? 108
                  : japanese.length > 8
                  ? 30
                  : 44,
            ),
          ),
          const SizedBox(height: Space.lg),
          Text(
            'Think of the answer, then tap the card',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ],
      ),
    ),
  );
}

class FlashcardButtons extends StatelessWidget {
  const FlashcardButtons({required this.onRate, super.key});

  final ValueChanged<bool> onRate;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Row(
            spacing: Space.md,
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: context.colors.accentSoft,
                    foregroundColor: context.colors.text,
                  ),
                  onPressed: () => onRate(false),
                  child: const Text('Not yet', textAlign: TextAlign.center),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => onRate(true),
                  child: const Text('I knew it', textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
