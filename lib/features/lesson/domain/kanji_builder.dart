import 'dart:math';

import '../../learn/domain/course.dart';
import '../../writing/domain/stroke.dart';
import 'exercise.dart';

/// Turns kanji into a playable sequence: meet them two at a time and learn
/// their meanings, write each one, then read them inside words.
class KanjiBuilder {
  KanjiBuilder({
    required this.lesson,
    required this.random,
    required this.canSay,
    required this.strokesOf,
  });

  final Lesson lesson;
  final Random random;
  final bool Function(String japanese) canSay;
  final List<Stroke>? Function(String character) strokesOf;

  List<LessonStep> build() {
    final steps = <LessonStep>[];
    for (var start = 0; start < lesson.kanji.length; start += 2) {
      final group = lesson.kanji.skip(start).take(2).toList();
      steps
        ..addAll([
          if (!lesson.isComplete)
            for (final kanji in group) introduce(kanji),
        ])
        ..addAll(_shuffled(group).map(_meaning));
    }
    final matched = _shuffled(lesson.kanji);
    return [
      ...steps,
      MatchExercise(
        pairs: [
          for (final kanji in matched) (kanji.character, kanji.shortMeaning),
        ],
        rightOrder: _shuffled(List.generate(lesson.kanji.length, (i) => i)),
        speech: [for (final kanji in matched) kanji.words.first.speech],
      ),
      for (final kanji in _shuffled(lesson.kanji)) ?_write(kanji),
      for (final (index, kanji) in _shuffled(lesson.kanji).take(3).indexed)
        _read(kanji, index),
    ];
  }

  Introduction introduce(Kanji kanji) => Introduction(
    japanese: kanji.character,
    meaning: kanji.meaning,
    speech: kanji.words.first.speech,
    reading: kanji.readings,
    strokes: strokesOf(kanji.character),
    words: kanji.words,
  );

  /// A practice question, changing type from one to the next.
  LessonStep review(Kanji kanji, int index) => switch (index % 4) {
    0 => _toCharacter(kanji),
    1 => _read(kanji, 1),
    2 => _write(kanji) ?? _meaning(kanji),
    _ => _meaning(kanji),
  };

  static String _means(Kanji kanji) =>
      '${kanji.character} means "${kanji.meaning}".';

  WritingExercise? _write(Kanji kanji) => WritingExercise.forKanji(
    kanji,
    strokesOf(kanji.character),
    showOutline: !lesson.isComplete,
  );

  ChoiceExercise _choose(
    Kanji kanji,
    ExerciseKind kind,
    String Function(Kanji) label, {
    required String prompt,
  }) {
    final options = _shuffled([
      kanji,
      ..._shuffled(lesson.kanji.where((other) => other != kanji)).take(3),
    ]);
    return ChoiceExercise(
      kind,
      item: kanji.reviewId,
      spoken: kanji.words.first.speech,
      prompt: prompt,
      choices: [
        for (final option in options)
          Choice(label(option), explanation: _means(option)),
      ],
      answer: options.indexOf(kanji),
      solution: _means(kanji),
    );
  }

  ChoiceExercise _meaning(Kanji kanji) => _choose(
    kanji,
    ExerciseKind.multipleChoice,
    (option) => option.meaning,
    prompt: kanji.character,
  );

  ChoiceExercise _toCharacter(Kanji kanji) => _choose(
    kanji,
    ExerciseKind.pickCharacter,
    (option) => option.character,
    prompt: kanji.meaning,
  );

  /// Asks for a word that uses the kanji: by choosing its reading, by typing
  /// it, or by hearing it.
  LessonStep _read(Kanji kanji, int index) {
    final word = kanji.words[random.nextInt(kanji.words.length)];
    return switch (index % 3) {
      1 => TypeExercise(
        item: kanji.reviewId,
        spoken: word.speech,
        prompt: word.japanese,
        hint: word.english,
        readings: [word.romaji, word.reading],
        solution: _reads(word),
      ),
      2 when canSay(word.speech) => hear(kanji, word),
      _ => _chooseWord(
        kanji,
        word,
        ExerciseKind.multipleChoice,
        (option) => option.reading,
        prompt: word.japanese,
        hint: word.english,
      ),
    };
  }

  ChoiceExercise hear(Kanji kanji, [KanjiWord? word]) => _chooseWord(
    kanji,
    word ?? kanji.words.first,
    ExerciseKind.listen,
    (option) => option.japanese,
    speech: (word ?? kanji.words.first).speech,
  );

  static String _reads(KanjiWord word) =>
      '${word.japanese} is read ${word.reading} (${word.romaji}).';

  ChoiceExercise _chooseWord(
    Kanji kanji,
    KanjiWord word,
    ExerciseKind kind,
    String Function(KanjiWord) label, {
    String? prompt,
    String? hint,
    String? speech,
  }) {
    // One word from each of the other kanji, so nothing is nearly right.
    final others = [
      for (final other in _shuffled(lesson.kanji))
        if (other != kanji) other.words[random.nextInt(other.words.length)],
    ].where((other) => other.reading != word.reading).take(3);
    final options = _shuffled([word, ...others]);
    return ChoiceExercise(
      kind,
      item: kanji.reviewId,
      spoken: word.speech,
      prompt: prompt,
      hint: hint,
      speech: speech,
      choices: [
        for (final option in options)
          Choice(
            label(option),
            explanation: _reads(option),
            speech: kind == ExerciseKind.listen ? null : option.speech,
          ),
      ],
      answer: options.indexOf(word),
      solution: '${_reads(word)} It means "${word.english}".',
    );
  }

  List<T> _shuffled<T>(Iterable<T> items) => items.toList()..shuffle(random);
}
