import '../../../core/utils/local_date.dart';

enum Memory {
  learning('Learning'),
  growing('Getting stronger'),
  strong('Strong');

  const Memory(this.label);
  final String label;
}

/// How well one character or word is remembered, and when to ask again.
///
/// Each right answer on or after the due date moves it one step up, which
/// makes the next gap longer. A wrong answer halves the step and brings it
/// back the next day.
class ReviewState {
  const ReviewState({
    required this.itemId,
    required this.step,
    required this.dueOn,
    required this.mistakes,
    required this.isMissed,
    required this.seenAt,
  });

  /// Days until the next review, by step.
  static const gaps = [1, 3, 7, 14, 30, 60, 120];

  final String itemId;
  final int step;
  final LocalDate dueOn;

  /// Wrong answers ever given.
  final int mistakes;

  /// Whether the latest answer was wrong.
  final bool isMissed;
  final DateTime seenAt;

  Memory get memory => switch (step) {
    <= 1 => Memory.learning,
    <= 3 => Memory.growing,
    _ => Memory.strong,
  };

  bool isDue(LocalDate today) => dueOn.compareTo(today) <= 0;

  ReviewState answered({required bool isCorrect, required DateTime now}) {
    final today = LocalDate.from(now);
    // Answering early proves little, so it does not lengthen the gap.
    final moves = !isCorrect || isDue(today);
    final next = !moves
        ? step
        : isCorrect
        ? (step + 1).clamp(0, gaps.length - 1)
        : step ~/ 2;
    return ReviewState(
      itemId: itemId,
      step: next,
      dueOn: !moves ? dueOn : today.addDays(isCorrect ? gaps[next] : 1),
      mistakes: mistakes + (isCorrect ? 0 : 1),
      isMissed: !isCorrect,
      seenAt: now,
    );
  }
}

abstract interface class ReviewRepository {
  Stream<List<ReviewState>> watchAll();

  /// Starts reviews, from [dueOn], for finished lessons' characters and words
  /// that have none yet.
  Future<void> enrol(LocalDate dueOn);

  /// Saves answers by item id: true for right.
  Future<void> record(Map<String, bool> results);
}
