import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/comic.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/status_views.dart';
import '../../../core/widgets/teacher.dart';
import '../../audio/data/audio_providers.dart';
import '../../audio/domain/speech_player.dart';
import '../../learn/data/drift_curriculum_repository.dart';
import '../../learn/domain/course.dart';
import '../../learn/presentation/places/backdrop.dart';
import '../../learn/presentation/places/place.dart';
import '../../learn/presentation/widgets/point_card.dart';
import '../../practice/domain/practice_book.dart';
import '../application/lesson_player.dart';
import '../domain/exercise.dart';
import '../domain/lesson_session.dart';
import 'widgets/choice_view.dart';
import 'widgets/completion_view.dart';
import 'widgets/dialogue_view.dart';
import 'widgets/flashcard_view.dart';
import 'widgets/introduction_view.dart';
import 'widgets/lesson_footer.dart';
import 'widgets/match_view.dart';
import 'widgets/teacher_reaction.dart';
import 'widgets/tile_view.dart';
import 'widgets/type_view.dart';
import 'widgets/writing_view.dart';

/// Asks before a session that is under way is left. The router checks with it,
/// since the Back button of a browser never reaches the page itself.
class LeaveGuard {
  Future<bool> Function()? _ask;
  Future<bool>? _asking;

  /// Going back again while the question is open does not ask it twice.
  FutureOr<bool> mayLeave() {
    final ask = _ask;
    if (ask == null) return true;
    return _asking ??= ask().whenComplete(() => _asking = null);
  }
}

final leaveGuardProvider = Provider((_) => LeaveGuard());

/// Plays a lesson or practice session full screen, without the navigation around it.
class LessonPlayerPage extends ConsumerWidget {
  const LessonPlayerPage({required this.request, super.key});

  final PlayRequest request;

  /// The place where the lesson's unit is on the Learn page.
  Scenery _scenery(Course? course) {
    if (request case PlayLesson(:final id)) {
      for (final unit in course?.units ?? const <CourseUnit>[]) {
        if (unit.lessons.any((lesson) => lesson.id == id)) {
          return sceneryOf(unit.id, unit.number);
        }
      }
    }
    return (place: Place.temple, isAutumn: false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = lessonPlayerProvider(request);
    final notifier = ref.read(provider.notifier);
    return Scaffold(
      body: Backdrop(
        scenery: _scenery(ref.watch(courseProvider).value),
        child: switch (ref.watch(provider)) {
          AsyncData(value: null) when request is PlayPractice => MessageView(
            title: 'Nothing to practice here',
            message: 'You are up to date. Pick something else to practice.',
            actionLabel: 'See all practice',
            onAction: () => context.go('/practice'),
          ),
          AsyncData(value: null) => MessageView(
            title: 'That lesson is not on the timetable',
            message: 'It may have moved. All lessons are listed under Learn.',
            actionLabel: 'See all lessons',
            onAction: () => context.go('/learn'),
          ),
          AsyncValue(value: final player?) => switch (player.session.phase) {
            SessionPhase.finished => CompletionView(
              player: player,
              request: request,
              onRetrySave: notifier.save,
            ),
            SessionPhase.outOfHearts => _OutOfHearts(
              onContinue: notifier.continueWithoutHearts,
              onRestart: () => ref.invalidate(provider),
            ),
            _ => _Playing(session: player.session, player: notifier),
          },
          AsyncError() => MessageView(
            title: 'This could not be opened',
            message: 'Your progress is safe. Try opening it again.',
            actionLabel: 'Try again',
            onAction: () => ref.invalidate(provider),
          ),
          _ => const PageSkeleton(),
        },
      ),
    );
  }
}

class _Playing extends ConsumerStatefulWidget {
  const _Playing({required this.session, required this.player});

  final LessonSession session;
  final LessonPlayer player;

  @override
  ConsumerState<_Playing> createState() => _PlayingState();
}

class _PlayingState extends ConsumerState<_Playing> {
  final _focus = FocusNode(debugLabel: 'lesson');
  late final SpeechPlayer _speech;
  late final LeaveGuard _guard;

  /// When the latest press began, until a button has used it, and when the
  /// latest press that a button used began. These are the times of the presses
  /// themselves, so a slow device that falls behind cannot tell them wrong.
  Duration? _pressedAt;
  Duration? _usedAt;
  static const _doubleClick = Duration(milliseconds: 400);

  /// Whether this is the second half of a double click. It would press a
  /// button on a screen the learner has not seen yet. Keys and screen readers
  /// press nothing, so they always get through.
  bool _isSecondClick() {
    final pressedAt = _pressedAt;
    if (pressedAt == null) return false;
    final usedAt = _usedAt;
    _pressedAt = null;
    _usedAt = pressedAt;
    if (usedAt == null) return false;
    // Zero means that the device does not say when presses happen.
    final gap = pressedAt - usedAt;
    return gap > Duration.zero && gap < _doubleClick;
  }

  /// The answer being put together: an index, tile order or typed text.
  Object? _answer;

  LessonSession get _session => widget.session;
  bool get _isPractice => widget.player.request is PlayPractice;

  /// A flashcard's answer is whether it has been turned over.
  bool get _isFlipped => _answer == true;

  void _flip() => _setAnswer(true);

  void _rate(bool knew) {
    if (!_isFlipped) return;
    widget.player
      ..submit((_session.current as Flashcard).grade(knew))
      ..next();
  }

  bool get _isGraded => _session.phase == SessionPhase.feedback;

  @override
  void initState() {
    super.initState();
    // Fetched now because dispose may no longer use ref.
    _speech = ref.read(speechPlayerProvider);
    _guard = ref.read(leaveGuardProvider).._ask = _confirmLeaving;
    HardwareKeyboard.instance.addHandler(_onStrayKey);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ready before the first answer.
    precacheImage(Teacher.picture, context);
  }

  @override
  void didUpdateWidget(_Playing old) {
    super.didUpdateWidget(old);
    final moved = old.session.moves != _session.moves;
    if (moved) {
      _answer = null;
      _speech.stop();
    }
    // Keep the keyboard working after a button or text field goes away. A
    // typing question takes focus for its own field instead.
    if (moved && _session.current is! TypeExercise || _isGraded) {
      _focus.requestFocus();
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onStrayKey);
    // The next lesson may have taken over already.
    if (_guard._ask == _confirmLeaving) _guard._ask = null;
    _speech.stop();
    _focus.dispose();
    super.dispose();
  }

  void _setAnswer(Object? answer) => setState(() => _answer = answer);

  /// What the main button does now, or null when there is nothing to check.
  VoidCallback? get _primary {
    final action = _action;
    if (action == null) return null;
    return () {
      if (!_isSecondClick()) action();
    };
  }

  VoidCallback? get _action {
    if (_isGraded) return widget.player.next;
    final answer = _answer;
    return switch (_session.current) {
      Introduction() || Explanation() || Conversation() => widget.player.next,
      Flashcard() when !_isFlipped => _flip,
      final ChoiceExercise exercise when answer is int =>
        () => widget.player.submit(exercise.grade(answer)),
      final TileExercise exercise
          when answer is List<int> && answer.isNotEmpty =>
        () => widget.player.submit(
          exercise.grade([for (final index in answer) exercise.tiles[index]]),
        ),
      final TypeExercise exercise
          when answer is String && answer.trim().isNotEmpty =>
        () => widget.player.submit(exercise.grade(answer)),
      _ => null,
    };
  }

  /// Takes the keyboard back when nothing has it. A browser drops the focus
  /// when a text field goes away, and the lesson would stop hearing keys.
  bool _onStrayKey(KeyEvent event) {
    final focused = FocusManager.instance.primaryFocus;
    final isLost = focused == null || focused is FocusScopeNode;
    if (!isLost || !(ModalRoute.of(context)?.isCurrent ?? false)) return false;
    _focus.requestFocus();
    return _onKey(_focus, event) == KeyEventResult.handled;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      final action = _action;
      if (action == null) return KeyEventResult.ignored;
      action();
      return KeyEventResult.handled;
    }
    final step = _session.current;
    if (step is Flashcard) {
      if (!_isFlipped && key == LogicalKeyboardKey.space) {
        _flip();
        return KeyEventResult.handled;
      }
      final knew = switch (key) {
        LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.digit1 => false,
        LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.digit2 => true,
        _ => null,
      };
      if (!_isFlipped || knew == null) return KeyEventResult.ignored;
      _rate(knew);
      return KeyEventResult.handled;
    }
    if (step is ChoiceExercise && !_isGraded) {
      final number = int.tryParse(event.character ?? '');
      if (number != null && number >= 1 && number <= step.choices.length) {
        _setAnswer(number - 1);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  /// The router asks [_confirmLeaving] on the way out.
  void _leave() => context.canPop()
      ? context.pop()
      : context.go(_isPractice ? '/practice' : '/learn');

  Future<bool> _confirmLeaving() async {
    final started = _session.done > 0 || _session.firstTries > 0;
    if (started) {
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(_isPractice ? 'Stop practicing?' : 'Leave this lesson?'),
          content: Text(
            _isPractice
                ? 'Your answers so far will count, but you only earn XP by '
                      'finishing.'
                : 'You will need to start it again next time.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Leave'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep learning'),
            ),
          ],
        ),
      );
      if (leave != true || !mounted) return false;
      final messenger = ScaffoldMessenger.of(context);
      if (!await widget.player.saveUnfinished()) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Your answers could not be saved.')),
        );
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final place = TeacherPlace.of(context);
    final grade = _session.grade;
    final reaction = grade == null || !_isGraded
        ? null
        : TeacherReaction(
            isCorrect: grade.isCorrect,
            turn: _session.moves,
            earnedFlower: _session.earnedFlower,
          );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Listener(
        onPointerDown: (event) => _pressedAt = event.timeStamp,
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: _Header(session: _session, onClose: _leave),
            ),
            Expanded(
              child: Focus(
                focusNode: _focus,
                autofocus: true,
                onKeyEvent: _onKey,
                child: Column(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(child: _content(context)),
                          if (grade != null && _isGraded && grade.isCorrect)
                            Positioned.fill(
                              child: Confetti(key: ValueKey(_session.moves)),
                            ),
                          if (place == TeacherPlace.beside && reaction != null)
                            Positioned(
                              // Just right of the question, which is 608 wide.
                              left:
                                  MediaQuery.sizeOf(context).width / 2 +
                                  304 +
                                  Space.xl,
                              bottom: 0,
                              child: reaction,
                            ),
                        ],
                      ),
                    ),
                    if (place == TeacherPlace.above) ?reaction,
                    if (_session.current is Flashcard && _isFlipped)
                      FlashcardButtons(
                        onRate: (knew) {
                          if (!_isSecondClick()) _rate(knew);
                        },
                      )
                    else
                      LessonFooter(
                        label: switch (_session.current) {
                          _ when _isGraded => 'Continue',
                          Introduction() ||
                          Explanation() ||
                          Conversation() => 'Got it',
                          Flashcard() => 'Show answer',
                          MatchExercise() || WritingExercise() => null,
                          _ => 'Check',
                        },
                        onPressed: _primary,
                        grade: _session.grade,
                        flowerFor: _session.earnedFlower
                            ? _session.streak
                            : null,
                        spoken: switch (_session.current) {
                          final Exercise<Object?> exercise => exercise.spoken,
                          _ => null,
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context) => SingleChildScrollView(
    key: ValueKey(_session.moves),
    padding: const EdgeInsets.symmetric(
      horizontal: Space.lg,
      vertical: Space.sm,
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 608),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: context.motion(Motion.transition),
          curve: Motion.curve,
          builder: (_, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(24 * (1 - value), 0),
              child: child,
            ),
          ),
          child: _step(context),
        ),
      ),
    ),
  );

  /// Leaves out one kind of question, or null in the practice made of nothing
  /// else: skipping would leave nothing to practice.
  VoidCallback? _skip(ExerciseKind kind, PracticeMode only) =>
      widget.player.request == PlayPractice(only)
      ? null
      : () => widget.player.skip(kind);

  Widget _step(BuildContext context) {
    final step = _session.current;
    if (step is Introduction) return IntroductionView(step: step);
    if (step is Conversation) {
      final speech = ref.watch(activeSpeechProvider).value;
      final canListen =
          speech != null &&
          step.dialogue.lines.any(
            (line) => speech.canSay(line.sentence.text.japanese),
          );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            canListen ? 'Read and listen' : 'Read the conversation',
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: Space.sm),
          DialogueView(dialogue: step.dialogue),
        ],
      );
    }
    if (step is Explanation) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('How it works', style: context.text.headlineSmall),
          const SizedBox(height: Space.lg),
          PointCard(point: step.point),
        ],
      );
    }
    final answer = _answer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          (step as Exercise).kind.instruction,
          style: context.text.headlineSmall,
        ),
        switch (step) {
          ChoiceExercise() => ChoiceView(
            exercise: step,
            selected: answer is int ? answer : null,
            isGraded: _isGraded,
            onSelect: _setAnswer,
            onSkipListening: _skip(ExerciseKind.listen, PracticeMode.listening),
          ),
          Flashcard() => FlashcardView(
            card: step,
            isFlipped: _isFlipped,
            onFlip: _flip,
            onRate: _rate,
          ),
          WritingExercise() => WritingView(
            exercise: step,
            isGraded: _isGraded,
            onDone: (misses) => widget.player.submit(step.grade(misses)),
            onSkip: _skip(ExerciseKind.write, PracticeMode.writing),
          ),
          MatchExercise() => MatchView(
            exercise: step,
            onDone: (slips) => widget.player.submit(step.grade(slips)),
          ),
          TileExercise() => TileView(
            exercise: step,
            chosen: answer is List<int> ? answer : const [],
            isGraded: _isGraded,
            onChanged: _setAnswer,
          ),
          TypeExercise() => TypeView(
            exercise: step,
            isGraded: _isGraded,
            onChanged: _setAnswer,
            onSubmit: () => _action?.call(),
          ),
        },
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.session, required this.onClose});

  final LessonSession session;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.sm,
          Space.sm,
          Space.lg,
          Space.sm,
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Leave lesson',
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: context.colors.ink, width: 2.5),
                ),
                child: ProgressBar(
                  value: session.progress,
                  label: 'Lesson progress',
                  height: 18,
                ),
              ),
            ),
            if (session.hearts case final hearts?) ...[
              const SizedBox(width: Space.lg),
              Semantics(
                label: hearts == 1 ? '1 heart left' : '$hearts hearts left',
                excludeSemantics: true,
                child: Row(
                  children: [
                    Icon(Icons.favorite_rounded, color: context.colors.accent),
                    const SizedBox(width: Space.xs),
                    Text('$hearts', style: context.text.titleLarge),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _OutOfHearts extends StatelessWidget {
  const _OutOfHearts({required this.onContinue, required this.onRestart});

  final VoidCallback onContinue;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: MessageView(
          title: 'Out of hearts',
          message:
              'Mistakes are how you learn. Keep going without hearts, or start '
              'this lesson again.',
          actionLabel: 'Keep going',
          onAction: onContinue,
        ),
      ),
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: TextButton(
            onPressed: onRestart,
            child: const Text('Start again'),
          ),
        ),
      ),
    ],
  );
}
