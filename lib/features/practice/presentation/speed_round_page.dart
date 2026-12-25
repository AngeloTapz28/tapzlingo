import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_theme.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/comic.dart';
import '../../../core/widgets/status_views.dart';
import '../../audio/data/audio_providers.dart';
import '../../audio/domain/speech_player.dart';
import '../../gamification/data/drift_progress_repository.dart';
import '../../gamification/domain/lesson_reward.dart';
import '../../learn/presentation/places/backdrop.dart';
import '../../learn/presentation/places/place.dart';
import '../../lesson/application/lesson_player.dart';
import '../../lesson/presentation/widgets/answer_tile.dart';
import '../../profile/data/drift_learner_repository.dart';
import '../data/drift_review_repository.dart';
import '../data/speed_record_repository.dart';
import '../domain/speed_round.dart';
import 'widgets/speed_views.dart';

enum _Phase { ready, playing, finished }

/// Sixty seconds of quick questions about everything learned so far.
///
/// Answers do not change when something is reviewed: guessing against the
/// clock says little about what is remembered.
class SpeedRoundPage extends ConsumerStatefulWidget {
  const SpeedRoundPage({super.key});

  @override
  ConsumerState<SpeedRoundPage> createState() => _SpeedRoundPageState();
}

class _SpeedRoundPageState extends ConsumerState<SpeedRoundPage>
    with SingleTickerProviderStateMixin {
  /// Long enough for the second half of a double click to do nothing.
  static const _afterRight = Duration(milliseconds: 300);

  /// Time to see the right answer. It also makes guessing slower than knowing.
  static const _afterWrong = Duration(milliseconds: 1200);

  /// Someone still tapping answers must not start the next round by accident.
  static const _calmDown = Duration(seconds: 1);

  late final AnimationController _time;
  late final AppLifecycleListener _lifecycle;
  final _focus = FocusNode(debugLabel: 'speed round');
  Timer? _next;

  SpeedDeck? _deck;
  _Phase _phase = _Phase.ready;
  late SpeedQuestion _question;
  int? _chosen;
  int _right = 0;
  final _missed = <SpeedItem>[];

  int _bestBefore = 0;
  SaveStatus _save = SaveStatus.none;
  LessonReward? _reward;

  @override
  void initState() {
    super.initState();
    _time =
        AnimationController(
          vsync: this,
          duration: SpeedDeck.roundLength,
          // Reduced motion shortens animations, but a minute stays a minute.
          animationBehavior: AnimationBehavior.preserve,
        )..addStatusListener((status) {
          if (status.isCompleted) _finish();
        });
    // The clock waits while the app is out of sight, for a phone call say.
    _lifecycle = AppLifecycleListener(
      onHide: _time.stop,
      onShow: () {
        if (_phase == _Phase.playing) _time.forward();
      },
    );
  }

  @override
  void dispose() {
    _next?.cancel();
    _lifecycle.dispose();
    _time.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _start() {
    _bestBefore = ref.read(speedRecordProvider).value ?? 0;
    setState(() {
      _phase = _Phase.playing;
      _question = _deck!.next();
      _chosen = null;
      _right = 0;
      _missed.clear();
      _save = SaveStatus.none;
      _reward = null;
    });
    _focus.requestFocus();
    _time.forward(from: 0);
  }

  void _answer(int index) {
    if (_phase != _Phase.playing || _chosen != null) return;
    final isRight = index == _question.answer;
    setState(() {
      _chosen = index;
      if (isRight) {
        _right++;
      } else if (!_missed.contains(_question.item)) {
        _missed.add(_question.item);
      }
    });
    _play(isRight ? SoundEffect.correct : SoundEffect.wrong);
    _next = Timer(isRight ? _afterRight : _afterWrong, () {
      setState(() {
        _question = _deck!.next();
        _chosen = null;
      });
    });
  }

  void _finish() {
    _next?.cancel();
    setState(() => _phase = _Phase.finished);
    _play(SoundEffect.finish);
    unawaited(_saveResult());
  }

  SpeedResult get _result => SpeedResult(right: _right, missed: _missed);

  Future<void> _saveResult() async {
    final result = _result;
    // Fetched now, because the learner may leave before it is all saved.
    final record = ref.read(speedRecordRepositoryProvider);
    final progress = ref.read(progressRepositoryProvider);
    setState(() => _save = SaveStatus.saving);
    final calm = Future<void>.delayed(_calmDown);
    LessonReward? reward;
    var status = SaveStatus.saved;
    try {
      if (result.right > 0) {
        // First, because saving it twice does no harm if the rest fails.
        await record.save(result.right);
        reward = await progress.recordPractice(
          xp: result.xp,
          results: const {},
        );
      }
    } on Object {
      status = SaveStatus.failed;
    }
    await calm;
    if (!mounted) return;
    setState(() {
      _save = status;
      _reward = reward;
    });
  }

  void _play(SoundEffect effect) {
    if (ref.read(settingsProvider).value?.soundEffects ?? false) {
      ref.read(soundEffectsProvider).play(effect);
    }
  }

  void _leave() => context.canPop() ? context.pop() : context.go('/practice');

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent || _phase != _Phase.playing) {
      return KeyEventResult.ignored;
    }
    final number = int.tryParse(event.character ?? '') ?? 0;
    if (number < 1 || number > _question.choices.length) {
      return KeyEventResult.ignored;
    }
    _answer(number - 1);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    // Watched until the round is over, so they are ready when it needs them.
    final best = ref.watch(speedRecordProvider).value ?? 0;
    ref.watch(settingsProvider);
    final book = ref.watch(practiceBookProvider);
    if (book.value case final value?) {
      _deck ??= SpeedDeck(value, ref.read(randomProvider));
    }
    final deck = _deck;
    if (deck == null) {
      return Scaffold(
        body: book.hasError
            ? MessageView(
                title: 'This could not be opened',
                message: 'Your progress is safe. Try opening it again.',
                actionLabel: 'Try again',
                onAction: () => ref.invalidate(reviewsProvider),
              )
            : const PageSkeleton(),
      );
    }
    return Scaffold(
      body: Backdrop(
        scenery: const (place: Place.fuji, isAutumn: true),
        child: SafeArea(
          child: Focus(
            focusNode: _focus,
            onKeyEvent: _onKey,
            child: switch (_phase) {
              _Phase.ready when !deck.canPlay => MessageView(
                title: 'Learn a little more first',
                message:
                    'The speed round needs at least four characters or words '
                    'that you have learned.',
                actionLabel: 'See lessons',
                onAction: () => context.go('/learn'),
              ),
              _Phase.ready => SpeedReadyView(
                best: best,
                onStart: _start,
                onLeave: _leave,
              ),
              _Phase.playing => _playing(context),
              _Phase.finished => SpeedFinishedView(
                result: _result,
                bestBefore: _bestBefore,
                save: _save,
                reward: _reward,
                onAgain: _start,
                onRetrySave: _saveResult,
                onLeave: _leave,
              ),
            },
          ),
        ),
      ),
    );
  }

  Widget _playing(BuildContext context) {
    final item = _question.item;
    return Column(
      children: [
        SpeedHeader(time: _time, right: _right, onLeave: _leave),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Space.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // One height for every question, so that the answers stay
                    // under the learner's fingers.
                    SizedBox(
                      height: 150,
                      child: Semantics(
                        liveRegion: true,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            children: [
                              Text(
                                item.japanese,
                                style:
                                    AppType.japanese(
                                      item.isCharacter ? 88 : 52,
                                      color: context.colors.text,
                                    ).copyWith(
                                      shadows: Comic.outline(
                                        context.colors.surface,
                                      ),
                                    ),
                              ),
                              if (item.reading case final reading?)
                                Text(
                                  reading,
                                  style: AppType.japanese(
                                    20,
                                    color: context.colors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.lg),
                    for (final (index, choice) in _question.choices.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Space.md),
                        child: AnswerTile(
                          // New tiles each time, so no colour lingers.
                          key: ValueKey((_question, index)),
                          number: index + 1,
                          label: choice.meaning,
                          look: switch (_chosen) {
                            null => TileLook.idle,
                            _ when index == _question.answer =>
                              TileLook.correct,
                            final chosen when index == chosen => TileLook.wrong,
                            _ => TileLook.idle,
                          },
                          onTap: () => _answer(index),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
