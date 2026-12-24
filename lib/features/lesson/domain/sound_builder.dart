import 'dart:math';

import '../../learn/domain/course.dart';
import 'exercise.dart';

/// Turns the words of a sound lesson, about small っ or long ー, into a
/// playable sequence: read each word, then spell, type or recognise it.
///
/// Wrong choices are the same word with the beat missing, too long, or
/// written with the wrong character, because that is what has to be noticed.
class SoundBuilder {
  SoundBuilder({
    required this.lesson,
    required this.random,
    required this.canSay,
  });

  final Lesson lesson;
  final Random random;
  final bool Function(String japanese) canSay;

  List<LessonStep> build() {
    final point = lesson.sound!;
    final steps = <LessonStep>[];
    for (var start = 0; start < point.words.length; start += 2) {
      final group = point.words.skip(start).take(2).toList();
      steps
        ..addAll([if (!lesson.isComplete) ...group.map(introduce)])
        ..addAll(_shuffled(group).map(_read));
    }
    final pairs = _shuffled(point.words).take(5).toList();
    return [
      // Someone repeating a lesson has read this already.
      if (!lesson.isComplete) Explanation(point),
      ...steps,
      MatchExercise(
        pairs: [for (final word in pairs) (word.japanese, word.english)],
        rightOrder: _shuffled(List.generate(pairs.length, (i) => i)),
        speech: [for (final word in pairs) word.japanese],
      ),
      for (final (index, word) in _shuffled(point.words).indexed)
        review(word, index),
    ];
  }

  static Introduction introduce(SoundWord word) => Introduction(
    japanese: word.japanese,
    romaji: word.romaji,
    meaning: word.english,
    speech: word.japanese,
    teachesReading: true,
  );

  /// Changes type from one to the next.
  LessonStep review(SoundWord word, int index) => switch (index % 4) {
    0 => _spell(word),
    1 => _type(word),
    2 when canSay(word.japanese) => hear(word),
    2 => _spell(word),
    _ => _read(word),
  };

  static String _reads(Spelling spelling) =>
      '${spelling.japanese} is read "${spelling.romaji}".';

  static String _solution(SoundWord word) =>
      '${_reads(word.spelling)} It means "${word.english}".';

  ChoiceExercise _choose(
    SoundWord word,
    ExerciseKind kind,
    String Function(Spelling) label, {
    String? prompt,
    String? hint,
    String? speech,
  }) {
    final options = _shuffled([word.spelling, ...word.wrong]);
    return ChoiceExercise(
      kind,
      item: word.reviewId,
      spoken: word.japanese,
      prompt: prompt,
      hint: hint,
      speech: speech,
      choices: [
        for (final option in options)
          Choice(label(option), explanation: _reads(option)),
      ],
      answer: options.indexOf(word.spelling),
      solution: _solution(word),
    );
  }

  ChoiceExercise _read(SoundWord word) => _choose(
    word,
    ExerciseKind.multipleChoice,
    (spelling) => spelling.romaji,
    prompt: word.japanese,
    hint: word.english,
  );

  ChoiceExercise _spell(SoundWord word) => _choose(
    word,
    ExerciseKind.spell,
    (spelling) => spelling.japanese,
    prompt: word.romaji,
    hint: word.english,
  );

  ChoiceExercise hear(SoundWord word) => _choose(
    word,
    ExerciseKind.listen,
    (spelling) => spelling.japanese,
    speech: word.japanese,
  );

  TypeExercise _type(SoundWord word) => TypeExercise(
    item: word.reviewId,
    spoken: word.japanese,
    prompt: word.japanese,
    hint: word.english,
    readings: [word.romaji],
    solution: _solution(word),
  );

  List<T> _shuffled<T>(Iterable<T> items) => items.toList()..shuffle(random);
}
