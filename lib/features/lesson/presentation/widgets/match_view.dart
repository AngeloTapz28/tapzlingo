import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/tokens.dart';
import '../../../audio/presentation/tap_to_hear.dart';
import '../../domain/exercise.dart';
import 'answer_tile.dart';

class MatchView extends ConsumerStatefulWidget {
  const MatchView({required this.exercise, required this.onDone, super.key});

  final MatchExercise exercise;

  /// Called once with the number of wrong pairs tried.
  final ValueChanged<int> onDone;

  @override
  ConsumerState<MatchView> createState() => _MatchViewState();
}

class _MatchViewState extends ConsumerState<MatchView> {
  final _matched = <int>{};
  int? _left;
  int? _right;
  int _slips = 0;
  Timer? _clearing;

  @override
  void dispose() {
    _clearing?.cancel();
    super.dispose();
  }

  void _pick({int? left, int? right}) {
    final exercise = widget.exercise;
    if (left != null && !exercise.matchesReadings) {
      sayIfPossible(ref, exercise.speech[left]);
    }
    if (_clearing?.isActive ?? false) {
      // Still showing a wrong pair: the next tap starts afresh.
      _clearing!.cancel();
      _left = _right = null;
    }
    setState(() {
      _left = left ?? _left;
      _right = right ?? _right;
      if (_left == null || _right == null) return;
      if (_left == _right) {
        _matched.add(_left!);
        if (exercise.matchesReadings) {
          sayIfPossible(ref, exercise.speech[_left!]);
        }
        _left = _right = null;
      } else {
        _slips++;
        _clearing = Timer(
          const Duration(milliseconds: 700),
          () => setState(() => _left = _right = null),
        );
      }
    });
    if (_matched.length == widget.exercise.pairs.length) widget.onDone(_slips);
  }

  TileLook _look(int pair, int? picked) {
    if (_matched.contains(pair)) return TileLook.spent;
    if (pair != picked) return TileLook.idle;
    return _left != null && _right != null ? TileLook.wrong : TileLook.selected;
  }

  @override
  Widget build(BuildContext context) {
    final pairs = widget.exercise.pairs;
    Widget tile(int pair, {required bool isLeft}) => AnswerTile(
      label: isLeft ? pairs[pair].$1 : pairs[pair].$2,
      look: _look(pair, isLeft ? _left : _right),
      onTap: _matched.contains(pair)
          ? null
          : () => isLeft ? _pick(left: pair) : _pick(right: pair),
    );
    return Padding(
      padding: const EdgeInsets.only(top: Space.lg),
      child: Column(
        children: [
          for (var row = 0; row < pairs.length; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.md,
                  children: [
                    Expanded(child: tile(row, isLeft: true)),
                    Expanded(
                      child: tile(
                        widget.exercise.rightOrder[row],
                        isLeft: false,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
