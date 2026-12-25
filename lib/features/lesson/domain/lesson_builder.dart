import 'dart:math';

import '../../learn/domain/course.dart';
import '../../writing/domain/stroke.dart';
import 'exercise.dart';
import 'grammar_builder.dart';
import 'kanji_builder.dart';
import 'sentence_exercises.dart';
import 'sound_builder.dart';

/// Turns lesson content into a playable sequence: meet items two at a time
/// and recognise them, match them all, then recall each in a harder way.
class LessonBuilder {
  LessonBuilder({
    required this.course,
    required this.lesson,
    required this.random,
    required this.canSay,
    this.showRomaji = true,
    this.strokesOf = _noStrokes,
  });

  static List<Stroke>? _noStrokes(String character) => null;

  static const _choiceCount = 4;
  static const _maxPairs = 5;

  final Course course;
  final Lesson lesson;
  final Random random;

  /// Whether some Japanese can be heard on this device.
  final bool Function(String japanese) canSay;

  /// Whether explanations give sentences in romaji.
  final bool showRomaji;

  /// The strokes of a character, where they are known.
  final List<Stroke>? Function(String character) strokesOf;

  late final _sentences = SentenceExercises(
    random: random,
    showRomaji: showRomaji,
  );

  List<LessonStep> build() => lesson.sentences.isNotEmpty
      ? GrammarBuilder(
          lesson: lesson,
          random: random,
          canSay: canSay,
          showRomaji: showRomaji,
        ).build()
      : lesson.kanji.isNotEmpty
      ? KanjiBuilder(
          lesson: lesson,
          random: random,
          canSay: canSay,
          strokesOf: strokesOf,
        ).build()
      : lesson.sound != null
      ? SoundBuilder(lesson: lesson, random: random, canSay: canSay).build()
      : lesson.kana.isNotEmpty
      ? _kanaLesson()
      : _wordLesson();

  // Characters

  List<LessonStep> _kanaLesson() => [
    ..._meetAndRecognise(lesson.kana, introduceKana, _kanaToSound),
    _match([
      for (final kana in lesson.kana)
        (kana.character, kana.romaji, kana.character),
    ], matchesReadings: true),
    // Pairs such as きゃ are two characters already written before.
    for (final kana in _shuffled(lesson.kana).take(3)) ?writeKana(kana),
    for (final (index, kana) in _shuffled(lesson.kana).indexed)
      switch (index % 3) {
        0 => _soundToKana(kana),
        1 => _typeKana(kana),
        _ => _canHear(kana) ? hearKana(kana) : _soundToKana(kana),
      },
  ];

  /// を sounds exactly like お, so it cannot be a listening question.
  bool _canHear(Kana kana) =>
      _sound(kana) == kana.romaji && canSay(kana.character);

  static String _sound(Kana kana) => kana.romaji.split(' ').first;

  WritingExercise? writeKana(Kana kana) => WritingExercise.forKana(
    kana,
    strokesOf(kana.character),
    showOutline: !lesson.isComplete,
  );

  Introduction introduceKana(Kana kana) => Introduction(
    strokes: strokesOf(kana.character),
    japanese: kana.character,
    meaning: kana.romaji,
    speech: kana.character,
  );

  static String _readAs(Kana kana) =>
      '${kana.character} is read "${kana.romaji}".';

  /// Others from this lesson first, then ones already taught, so a wrong
  /// choice is never a character the learner has yet to meet.
  List<Kana> _otherKana(Kana kana) {
    final stage = course.units
        .firstWhere((unit) => unit.lessons.any((l) => l.id == lesson.id))
        .stage;
    final rest = [
      for (final unit in course.unitsIn(stage))
        for (final other in unit.lessons)
          if (other.number < lesson.number) ...other.kana,
    ];
    // お and を, or じ and ぢ, sound the same, so only one may be offered.
    final sounds = {_sound(kana)};
    return [..._shuffled(lesson.kana), ..._shuffled(rest)]
        .where((other) => sounds.add(_sound(other)))
        .take(_choiceCount - 1)
        .toList();
  }

  ChoiceExercise _kanaChoice(
    ExerciseKind kind,
    Kana kana,
    String Function(Kana) label, {
    String? prompt,
    String? speech,
  }) {
    final options = _shuffled([kana, ..._otherKana(kana)]);
    return ChoiceExercise(
      kind,
      prompt: prompt,
      speech: speech,
      item: kana.reviewId,
      spoken: kana.character,
      choices: [
        for (final option in options)
          Choice(label(option), explanation: _readAs(option)),
      ],
      answer: options.indexOf(kana),
      solution: _readAs(kana),
    );
  }

  ChoiceExercise _kanaToSound(Kana kana) => _kanaChoice(
    ExerciseKind.multipleChoice,
    kana,
    (option) => option.romaji,
    prompt: kana.character,
  );

  ChoiceExercise _soundToKana(Kana kana) => _kanaChoice(
    ExerciseKind.pickCharacter,
    kana,
    (option) => option.character,
    prompt: kana.romaji,
  );

  ChoiceExercise hearKana(Kana kana) => _kanaChoice(
    ExerciseKind.listen,
    kana,
    (option) => option.character,
    speech: kana.character,
  );

  static TypeExercise _typeKana(Kana kana) => TypeExercise(
    item: kana.reviewId,
    spoken: kana.character,
    prompt: kana.character,
    readings: [
      // "o (wo)" lists both accepted spellings.
      ...kana.romaji.split(' ').map((r) => r.replaceAll(RegExp('[()]'), '')),
      if (kana.romaji == 'n') 'nn',
    ],
    solution: _readAs(kana),
  );

  /// A practice question, changing type from one to the next.
  LessonStep reviewKana(Kana kana, int index) => switch (index % 4) {
    0 => _soundToKana(kana),
    1 => _typeKana(kana),
    2 when _canHear(kana) => hearKana(kana),
    _ => _kanaToSound(kana),
  };

  // Words

  List<LessonStep> _wordLesson() {
    final used = <ExerciseKind, int>{};
    return [
      ..._meetAndRecognise(lesson.words, introduceWord, _wordToMeaning),
      _match([
        for (final word in lesson.words)
          (word.japanese, _short(word), word.speech),
      ]),
      for (final word in _shuffled(lesson.words)) recallWord(word, used),
    ];
  }

  static String _short(Word word) => LearnedItem.shortened(word.english);

  static String _means(Word word) => word.needsReading
      ? '${word.japanese} (${word.reading}) means "${word.english}".'
      : '${word.japanese} means "${word.english}".';

  static Introduction introduceWord(Word word) => Introduction(
    word: word.id,
    japanese: word.japanese,
    reading: word.needsReading ? word.reading : null,
    romaji: word.romaji,
    meaning: word.english,
    speech: word.speech,
    exampleJapanese: word.example?.japanese,
    exampleReading: switch (word.example) {
      final example? when example.needsReading => example.reading,
      _ => null,
    },
    exampleEnglish: word.example?.english,
  );

  ChoiceExercise _wordChoice(
    ExerciseKind kind,
    Word word,
    String Function(Word) label, {
    String? prompt,
    String? hint,
    String? speech,
    String? promptSpeech,
    String? promptWord,
    String? solution,
  }) {
    final others = _shuffled(lesson.words.where((other) => other != word))
        .take(_choiceCount - 1);
    final options = _shuffled([word, ...others]);
    return ChoiceExercise(
      kind,
      item: word.reviewId,
      spoken: word.speech,
      prompt: prompt,
      hint: hint,
      speech: speech,
      promptSpeech: promptSpeech,
      promptWord: promptWord,
      choices: [
        for (final option in options)
          Choice(
            label(option),
            explanation: _means(option),
            word: label(option) == option.english ? option.id : null,
            reading: option.needsReading && label(option) == option.japanese
                ? option.reading
                : null,
            speech:
                kind != ExerciseKind.listen && label(option) == option.japanese
                ? option.speech
                : null,
          ),
      ],
      answer: options.indexOf(word),
      solution: solution ?? _means(word),
    );
  }

  ChoiceExercise _wordToMeaning(Word word) => _wordChoice(
    ExerciseKind.multipleChoice,
    word,
    (option) => option.english,
    prompt: word.japanese,
    promptSpeech: word.speech,
    hint: word.needsReading ? word.reading : null,
  );

  /// Picks whichever suitable question type this lesson has used least, so
  /// every lesson feels varied.
  LessonStep recallWord(Word word, Map<ExerciseKind, int> used) {
    final example = word.example;
    final options = <ExerciseKind, LessonStep Function()>{
      if (example != null &&
          word.japanese.allMatches(example.japanese).length == 1)
        ExerciseKind.fillBlank: () => _fillBlank(word, example),
      if (example != null && SentenceExercises.canArrange(example))
        ExerciseKind.arrange: () =>
            _sentences.arrange(example, item: word.reviewId),
      if (example != null && SentenceExercises.canTranslate(example))
        ExerciseKind.translate: () => _sentences.translate(
          example,
          item: word.reviewId,
          others: [
            for (final other in lesson.words)
              if (other != word) ?other.example,
          ],
        ),
      if (canSay(word.speech)) ExerciseKind.listen: () => hearWord(word),
      // With romaji off, a word already in kana leaves nothing to type.
      if (word.reading.length <= 10 && (showRomaji || word.needsReading))
        ExerciseKind.type: () => _typeWord(word),
      ExerciseKind.multipleChoice: () => _meaningToWord(word),
    };
    final kind = options.keys.reduce(
      (best, next) => (used[next] ?? 0) < (used[best] ?? 0) ? next : best,
    );
    used[kind] = (used[kind] ?? 0) + 1;
    return options[kind]!();
  }

  ChoiceExercise _meaningToWord(Word word) => _wordChoice(
    ExerciseKind.multipleChoice,
    word,
    (option) => option.japanese,
    prompt: word.english,
    promptWord: word.id,
  );

  ChoiceExercise hearWord(Word word) => _wordChoice(
    ExerciseKind.listen,
    word,
    (option) => option.japanese,
    speech: word.speech,
  );

  TypeExercise _typeWord(Word word) => TypeExercise(
    item: word.reviewId,
    spoken: word.speech,
    prompt: word.japanese,
    hint: word.english,
    // A word already in kana would only be copied, so it needs romaji.
    readings: [word.romaji, if (word.needsReading) word.reading],
    solution:
        '${word.japanese} is read '
        '"${showRomaji ? word.romaji : word.reading}".',
  );

  ChoiceExercise _fillBlank(Word word, Example example) => _wordChoice(
    ExerciseKind.fillBlank,
    word,
    (option) => option.japanese,
    prompt: example.japanese.replaceFirst(word.japanese, '＿＿'),
    hint: example.english,
    solution: _sentences.solutionFor(example),
  );

  // Shared

  List<LessonStep> _meetAndRecognise<T>(
    List<T> items,
    LessonStep Function(T) introduce,
    LessonStep Function(T) recognise,
  ) {
    final steps = <LessonStep>[];
    for (var start = 0; start < items.length; start += 2) {
      final group = items.sublist(start, min(start + 2, items.length));
      steps
        // Someone repeating a lesson has met these already.
        ..addAll([if (!lesson.isComplete) ...group.map(introduce)])
        ..addAll(_shuffled(group).map(recognise));
    }
    return steps;
  }

  MatchExercise _match(
    List<(String japanese, String meaning, String speech)> all, {
    bool matchesReadings = false,
  }) {
    final pairs = _shuffled(all).take(_maxPairs).toList();
    return MatchExercise(
      pairs: [for (final (japanese, meaning, _) in pairs) (japanese, meaning)],
      speech: [for (final (_, _, speech) in pairs) speech],
      matchesReadings: matchesReadings,
      rightOrder: _shuffled(List.generate(pairs.length, (i) => i)),
    );
  }

  List<T> _shuffled<T>(Iterable<T> items) => items.toList()..shuffle(random);
}
