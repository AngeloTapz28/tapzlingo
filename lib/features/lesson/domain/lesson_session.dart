import 'exercise.dart';

enum SessionPhase { asking, feedback, outOfHearts, finished }

/// The state of one play-through. Every change returns a new session, which
/// keeps the rules testable without any screens.
class LessonSession {
  const LessonSession._({
    required this.queue,
    required this.phase,
    required this.done,
    required this.firstTryCorrect,
    required this.firstTries,
    required this.answered,
    required this.missed,
    required this.moves,
    required this.streak,
    this.hearts,
    this.grade,
  });

  factory LessonSession.start(List<LessonStep> steps, {required bool hearts}) =>
      LessonSession._(
        queue: steps,
        phase: steps.isEmpty ? SessionPhase.finished : SessionPhase.asking,
        done: 0,
        firstTryCorrect: 0,
        firstTries: 0,
        answered: const {},
        missed: const {},
        moves: 0,
        streak: 0,
        hearts: hearts ? maxHearts : null,
      );

  static const maxHearts = 5;

  /// Steps still to do; the first is on screen.
  final List<LessonStep> queue;
  final SessionPhase phase;
  final int done;
  final int firstTryCorrect;
  final int firstTries;

  final Set<LessonStep> answered;

  /// Exercises answered wrongly at least once.
  final Set<LessonStep> missed;

  /// Goes up with every step, so a repeated question gets a fresh screen.
  final int moves;

  /// Right answers in a row, up to the latest one.
  final int streak;

  static const flowerEvery = 5;

  /// Whether the answer just given earned a flower mark from the teacher.
  bool get earnedFlower =>
      phase == SessionPhase.feedback &&
      grade!.isCorrect &&
      streak % flowerEvery == 0;

  /// Null when the learner plays without hearts.
  final int? hearts;

  /// The verdict on the current answer, during feedback.
  final Grade? grade;

  LessonStep get current => queue.first;
  double get progress => done / (done + queue.length);
  double get accuracy => firstTries == 0 ? 1 : firstTryCorrect / firstTries;
  bool get isPerfect => missed.isEmpty;

  /// Every item tested so far, and whether it was right each first time.
  Map<String, bool> get results {
    final results = <String, bool>{};
    for (final step in answered.whereType<Exercise<Object?>>()) {
      if (step.item case final item?) {
        results[item] = (results[item] ?? true) && !missed.contains(step);
      }
    }
    return results;
  }

  LessonSession answer(Grade grade) {
    assert(phase == SessionPhase.asking);
    final isRetry = missed.contains(current);
    return _copy(
      phase: SessionPhase.feedback,
      grade: grade,
      firstTries: firstTries + (isRetry ? 0 : 1),
      firstTryCorrect: firstTryCorrect + (!isRetry && grade.isCorrect ? 1 : 0),
      answered: {...answered, current},
      missed: grade.isCorrect ? missed : {...missed, current},
      streak: grade.isCorrect ? streak + 1 : 0,
      hearts: hearts == null || grade.isCorrect ? hearts : hearts! - 1,
    );
  }

  /// Moves on after an introduction or feedback. Wrong answers come back at
  /// the end, so a lesson always finishes with everything answered.
  LessonSession next() {
    if (hearts == 0) return _copy(phase: SessionPhase.outOfHearts);
    final repeat = grade != null && !grade!.isCorrect && grade!.askAgain;
    final rest = [...queue.skip(1), if (repeat) current];
    return _copy(
      queue: rest,
      phase: rest.isEmpty ? SessionPhase.finished : SessionPhase.asking,
      done: done + (repeat ? 0 : 1),
      moves: moves + 1,
    );
  }

  /// Running out of hearts never blocks learning.
  LessonSession continueWithoutHearts() => LessonSession._(
    queue: queue,
    phase: SessionPhase.feedback,
    done: done,
    firstTryCorrect: firstTryCorrect,
    firstTries: firstTries,
    answered: answered,
    missed: missed,
    moves: moves,
    streak: streak,
    grade: grade,
  ).next();

  /// For learners who cannot listen, or cannot draw, right now.
  LessonSession without(ExerciseKind kind) {
    final rest = [
      for (final step in queue)
        if (step is! Exercise || step.kind != kind) step,
    ];
    return _copy(
      queue: rest,
      phase: rest.isEmpty ? SessionPhase.finished : SessionPhase.asking,
      moves: moves + 1,
    );
  }

  /// [grade] is cleared unless given: it only belongs to one answer.
  LessonSession _copy({
    List<LessonStep>? queue,
    SessionPhase? phase,
    int? done,
    int? firstTryCorrect,
    int? firstTries,
    Set<LessonStep>? answered,
    Set<LessonStep>? missed,
    int? moves,
    int? streak,
    int? hearts,
    Grade? grade,
  }) => LessonSession._(
    queue: queue ?? this.queue,
    phase: phase ?? this.phase,
    done: done ?? this.done,
    firstTryCorrect: firstTryCorrect ?? this.firstTryCorrect,
    firstTries: firstTries ?? this.firstTries,
    answered: answered ?? this.answered,
    missed: missed ?? this.missed,
    moves: moves ?? this.moves,
    streak: streak ?? this.streak,
    hearts: hearts ?? this.hearts,
    grade: grade ?? (phase == SessionPhase.outOfHearts ? this.grade : null),
  );
}
