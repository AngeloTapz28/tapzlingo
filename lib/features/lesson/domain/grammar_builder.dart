import 'dart:math';

import '../../learn/domain/course.dart';
import 'exercise.dart';
import 'sentence_exercises.dart';
import 'sentence_order.dart';

/// Turns the sentences of a lesson into a playable sequence.
///
/// A grammar lesson explains its point, fills the gap the point is about,
/// changes some endings, then uses each sentence. A conversation is heard in
/// full, then the learner gives their replies and uses the lines.
class GrammarBuilder {
  GrammarBuilder({
    required this.lesson,
    required this.random,
    required this.canSay,
    this.showRomaji = true,
  });

  final Lesson lesson;
  final Random random;
  final bool Function(String japanese) canSay;
  final bool showRomaji;

  late final _sentences = SentenceExercises(
    random: random,
    showRomaji: showRomaji,
  );

  List<GrammarSentence> get _all => lesson.sentences;

  /// Why a wrong choice is wrong. For verbs, the ending tells the story.
  static String _explain(GrammarSentence sentence, String option) =>
      switch (sentence.meanings[option]) {
        final meaning? => '$option means "$meaning".',
        null => _roles[option] ?? _explainEnding(option),
      };

  static String _explainEnding(String option) => switch (option) {
    _ when option.endsWith('ませんでした') => '$option means that it did not happen.',
    _ when option.endsWith('ません') => '$option means that it does not happen.',
    _ when option.endsWith('ました') => '$option means that it happened.',
    _ when option.endsWith('ます') =>
      '$option means that it happens, or will happen.',
    _ => '$option does not fit here.',
  };

  static const _roles = {
    'は': 'は marks the topic of the sentence.',
    'が': 'が marks what exists, or what is liked.',
    'を': 'を marks what an action is done to.',
    'に': 'に marks a time, a destination, or where something is.',
    'で': 'で marks where something is done, or what it is done with.',
    'と': 'と means "with" or "and".',
    'か': 'か turns a sentence into a question.',
    'です': 'です means "is".',
    'でした': 'でした means "was".',
    'ます': 'ます is only the ending of a verb.',
    'ました': 'ました is only the ending of a verb.',
    'どこ': 'どこ asks where.',
    'だれ': 'だれ asks who.',
    'いつ': 'いつ asks when.',
    'なに': 'なに asks what.',
    'なん': 'なん asks what.',
    'あります': 'あります is for things, not for people or animals.',
    'います': 'います is for people and animals.',
  };

  List<LessonStep> build() => lesson.dialogue == null
      ? _grammarLesson(lesson.grammar!)
      : _conversation(lesson.dialogue!);

  List<LessonStep> _conversation(Dialogue dialogue) {
    final lines = dialogue.lines;
    final replies = [
      for (var i = 1; i < lines.length; i++)
        if (lines[i].isLearner && !lines[i - 1].isLearner)
          _reply(dialogue, lines[i - 1].sentence, lines[i].sentence),
    ];
    return [
      if (!lesson.isComplete) Conversation(dialogue),
      for (final sentence in _shuffled(_all).take(4)) _fillGap(sentence),
      // In the order they are said, so the conversation can be followed.
      ...replies,
      for (final (index, sentence) in _shuffled(_all).take(6).indexed)
        recall(sentence, index),
    ];
  }

  /// Several replies would often make sense, so what to say is given.
  ChoiceExercise _reply(
    Dialogue dialogue,
    GrammarSentence said,
    GrammarSentence answer,
  ) => _choose(
    answer,
    ExerciseKind.reply,
    (text) => text.reading.replaceAll('。', ''),
    prompt: said.text.japanese,
    promptSpeech: said.text.japanese,
    hint: [
      if (said.text.needsReading) said.text.reading,
      'Say: ${answer.text.english}',
    ].join('\n\n'),
    among: [
      for (final line in dialogue.lines)
        if (line.isLearner) line.sentence,
    ],
  );

  List<LessonStep> _grammarLesson(GrammarPoint point) {
    final changes = _shuffled(point.changes).take(3).toList();
    return [
      // Someone repeating a lesson has read this already.
      if (!lesson.isComplete) Explanation(point),
      for (final sentence in _shuffled(_all).take(changes.isEmpty ? 5 : 4))
        _fillGap(sentence),
      ...changes.map(_change),
      for (final (index, sentence) in _shuffled(_all).indexed)
        recall(sentence, index),
    ];
  }

  static Introduction introduce(GrammarSentence sentence) => Introduction(
    japanese: sentence.text.japanese,
    reading: sentence.text.needsReading ? sentence.text.reading : null,
    romaji: sentence.text.romaji,
    meaning: sentence.text.english,
    speech: sentence.text.japanese,
  );

  /// Uses a whole sentence, changing type from one to the next.
  LessonStep recall(GrammarSentence sentence, int index) {
    final text = sentence.text;
    final item = sentence.reviewId;
    return switch (index % 4) {
      0 when SentenceExercises.canArrange(text) => _sentences.arrange(
        text,
        item: item,
      ),
      1 when SentenceExercises.canTranslate(text) => _sentences.translate(
        text,
        item: item,
        others: [
          for (final other in _all)
            if (other != sentence) other.text,
        ],
      ),
      2 when canSay(text.japanese) => hear(sentence),
      3 => _fillGap(sentence),
      _ => _meaning(sentence),
    };
  }

  ChoiceExercise _fillGap(GrammarSentence sentence) {
    final tokens = japaneseTiles(sentence.text.reading);
    final answer = tokens[sentence.gap];
    final options = _shuffled([answer, ...sentence.wrong]);
    return ChoiceExercise(
      ExerciseKind.fillBlank,
      item: sentence.reviewId,
      spoken: sentence.text.japanese,
      prompt: ([...tokens]..[sentence.gap] = '＿＿').join(' '),
      hint: sentence.text.english,
      choices: [
        for (final option in options)
          Choice(
            option,
            explanation: _explain(sentence, option),
            speech: saidAlone(option),
          ),
      ],
      answer: options.indexOf(answer),
      solution: _sentences.solutionFor(sentence.text),
    );
  }

  ChoiceExercise _choose(
    GrammarSentence sentence,
    ExerciseKind kind,
    String Function(Example) label, {
    String? prompt,
    String? hint,
    String? speech,
    String? promptSpeech,
    List<GrammarSentence>? among,
  }) {
    final others = _shuffled(
      (among ?? _all).where((other) => other != sentence),
    ).take(3);
    final options = _shuffled([sentence, ...others]);
    return ChoiceExercise(
      kind,
      item: sentence.reviewId,
      spoken: sentence.text.japanese,
      prompt: prompt,
      hint: hint,
      speech: speech,
      promptSpeech: promptSpeech,
      choices: [
        for (final option in options)
          Choice(
            label(option.text),
            explanation: '${option.text.japanese} ${option.text.english}',
            speech: kind == ExerciseKind.reply ? option.text.japanese : null,
          ),
      ],
      answer: options.indexOf(sentence),
      solution: '${sentence.text.japanese} ${sentence.text.english}',
    );
  }

  ChoiceExercise _meaning(GrammarSentence sentence) => _choose(
    sentence,
    ExerciseKind.multipleChoice,
    (text) => text.english,
    prompt: sentence.text.japanese,
    promptSpeech: sentence.text.japanese,
    hint: sentence.text.needsReading ? sentence.text.reading : null,
  );

  ChoiceExercise hear(GrammarSentence sentence) => _choose(
    sentence,
    ExerciseKind.listen,
    (text) => text.reading.replaceAll('。', ''),
    speech: sentence.text.japanese,
  );

  TypeExercise _change(GrammarChange change) => TypeExercise(
    kind: ExerciseKind.change,
    spoken: change.to.replaceAll(' ', ''),
    prompt: change.from,
    hint: change.english,
    readings: [change.to, change.romaji, ...change.also],
    solution: showRomaji
        ? '${change.from} becomes ${change.to} (${change.romaji}).'
        : '${change.from} becomes ${change.to}.',
  );

  List<T> _shuffled<T>(Iterable<T> items) => items.toList()..shuffle(random);
}
