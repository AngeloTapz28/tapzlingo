import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../writing/domain/stroke.dart';
import '../../../writing/presentation/stroke_painter.dart';
import '../../domain/exercise.dart';
import 'prompt.dart';

/// Draw a character one stroke at a time. A right stroke is replaced by a neat
/// one. A wrong one disappears, and from the second miss the way is shown.
class WritingView extends StatefulWidget {
  const WritingView({
    required this.exercise,
    required this.isGraded,
    required this.onDone,
    required this.onSkip,
    super.key,
  });

  static const padKey = ValueKey('writing pad');

  final WritingExercise exercise;
  final bool isGraded;

  /// Called once with the number of strokes tried again.
  final ValueChanged<int> onDone;

  /// Null when writing is the whole point.
  final VoidCallback? onSkip;

  @override
  State<WritingView> createState() => _WritingViewState();
}

class _WritingViewState extends State<WritingView> {
  int _done = 0;
  int _misses = 0;

  /// Misses on the current stroke.
  int _tries = 0;
  bool _showsNext = false;
  List<InkPoint> _ink = const [];

  List<Stroke> get _strokes => widget.exercise.strokes;
  bool get _isFinished => _done == _strokes.length;

  void _move(PointerEvent event, double side) {
    if (_isFinished) return;
    final scale = Stroke.size / side;
    setState(
      () => _ink = [
        ..._ink,
        (x: event.localPosition.dx * scale, y: event.localPosition.dy * scale),
      ],
    );
  }

  void _lift() {
    if (_isFinished || _ink.isEmpty) return;
    final drawn = Stroke(_ink);
    final isRight = _strokes[_done].matches(drawn);
    setState(() {
      _ink = const [];
      // Resting a hand on the pad is not a mistake.
      if (!isRight && drawn.isTap) return;
      if (isRight) {
        _done++;
        _tries = 0;
        _showsNext = false;
      } else {
        _misses++;
        _tries++;
        _showsNext = _tries >= 2;
      }
    });
    if (_isFinished) widget.onDone(_misses);
  }

  /// Asking counts as a miss, once for each stroke.
  void _showNext() => setState(() {
    if (_tries == 0) {
      _misses++;
      _tries = 1;
    }
    _showsNext = true;
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final exercise = widget.exercise;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Prompt(text: exercise.prompt),
        LayoutBuilder(
          builder: (context, constraints) {
            final side = math.min(constraints.maxWidth, 300.0);
            return Center(
              child: Semantics(
                label:
                    'Drawing area. Stroke ${math.min(_done + 1, _strokes.length)} '
                    'of ${_strokes.length}',
                // Claims every touch at once, so the page does not scroll away
                // under a stroke.
                child: RawGestureDetector(
                  gestures: {
                    EagerGestureRecognizer:
                        GestureRecognizerFactoryWithHandlers<
                          EagerGestureRecognizer
                        >(EagerGestureRecognizer.new, (_) {}),
                  },
                  child: Listener(
                    key: WritingView.padKey,
                    onPointerDown: (event) {
                      _ink = const [];
                      _move(event, side);
                    },
                    onPointerMove: (event) => _move(event, side),
                    onPointerUp: (_) => _lift(),
                    onPointerCancel: (_) => setState(() => _ink = const []),
                    child: Container(
                      width: side,
                      height: side,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(Corner.card),
                        border: Border.all(
                          color: _isFinished ? colors.primary : colors.line,
                          width: 2,
                        ),
                      ),
                      child: CustomPaint(
                        painter: StrokePainter(
                          guide: colors.line,
                          layers: [
                            if (exercise.showOutline)
                              (_strokes, colors.muted, 1),
                            if (_showsNext && !_isFinished)
                              ([_strokes[_done]], colors.yolk, 1),
                            (_strokes.take(_done).toList(), colors.text, 1),
                            if (_ink.isNotEmpty)
                              ([Stroke(_ink)], colors.accent, 1),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: Space.sm),
        Text(
          _isFinished
              ? exercise.grade(_misses).isCorrect
                    ? 'Well written!'
                    : 'All strokes done'
              : _tries > 0 && !_showsNext
              ? 'Not quite. Try that stroke again.'
              : 'Stroke ${_done + 1} of ${_strokes.length}',
          textAlign: TextAlign.center,
          style: context.text.titleMedium,
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton.icon(
              onPressed: _isFinished || _showsNext ? null : _showNext,
              icon: const Icon(Icons.lightbulb_outline_rounded),
              label: const Text('Show this stroke'),
            ),
            if (widget.onSkip case final skip?)
              TextButton(
                onPressed: widget.isGraded ? null : skip,
                child: const Text('I can\'t write now'),
              ),
          ],
        ),
      ],
    );
  }
}
