import '../../learn/domain/course.dart';
import '../../writing/domain/stroke.dart';
import 'typed_answer.dart';

/// One screen of a lesson: something new to look at, or a question.
sealed class LessonStep {
  const LessonStep();
}

/// Presents a character or word before it is first asked about.
class Introduction extends LessonStep {
  const Introduction({
    required this.japanese,
    required this.meaning,
    required this.speech,
    this.reading,
    this.romaji,
    this.exampleJapanese,
    this.exampleReading,
    this.exampleEnglish,
    this.strokes,
    this.words = const [],
    this.teachesReading = false,
    this.word,
  });

  /// The id of the word, if this is one.
  final String? word;

  final String japanese;
  final String meaning;
  final String speech;

  /// For characters the meaning is already the romaji.
  bool get isCharacter => romaji == null;

  /// Kana for a word written with kanji.
  final String? reading;
  final String? romaji;
  final String? exampleJapanese;
  final String? exampleReading;
  final String? exampleEnglish;

  /// Shown one after another, for characters.
  final List<Stroke>? strokes;

  /// Words that use a kanji.
  final List<KanjiWord> words;

  /// Whether the romaji is what is being learned, and so never hidden.
  final bool teachesReading;
}

/// Explains something before its questions.
class Explanation extends LessonStep {
  const Explanation(this.point);

  final TeachingPoint point;
}

/// A conversation to read and hear before taking part in it.
class Conversation extends LessonStep {
  const Conversation(this.dialogue);

  final Dialogue dialogue;
}

enum ExerciseKind {
  multipleChoice('Choose the right answer'),
  pickCharacter('Select the correct character'),
  match('Match the pairs'),
  arrange('Put the Japanese in order'),
  fillBlank('Fill in the missing word'),
  listen('What do you hear?'),
  translate('Translate this sentence'),
  type('Type how this is read'),
  spell('How is this written?'),
  change('Change it to match the meaning'),
  reply('Give this reply'),
  write('Write it, stroke by stroke'),
  flashcard('Do you remember this one?');

  const ExerciseKind(this.instruction);
  final String instruction;
}

class Grade {
  const Grade({
    required this.isCorrect,
    required this.solution,
    this.explanation,
    this.askAgain = true,
    this.missTitle = 'Not quite',
  });

  final bool isCorrect;

  /// The right answer, always shown.
  final String solution;

  /// Why the given answer was wrong.
  final String? explanation;

  /// Whether a wrong answer brings the question back later in the lesson.
  final bool askAgain;

  /// The heading when the answer was not right.
  final String missTitle;
}

/// [A] is the form an answer takes, such as the index of a choice.
sealed class Exercise<A> extends LessonStep {
  const Exercise(this.kind, {this.item, this.spoken});

  final ExerciseKind kind;

  /// The review id of what is being tested, if it is one single thing.
  final String? item;

  /// The Japanese to hear once the answer is known.
  final String? spoken;

  Grade grade(A answer);
}

class Choice {
  const Choice(
    this.label, {
    required this.explanation,
    this.reading,
    this.speech,
    this.word,
  });

  final String label;

  /// The id of the word meant by an English label. Null when a picture would
  /// give the answer away.
  final String? word;

  /// How a label with kanji is read, for learners who only know kana.
  final String? reading;

  /// Said when it is picked. Null when hearing it would give the answer away,
  /// or when it is English.
  final String? speech;

  /// What this choice really is, shown when it was picked by mistake.
  final String explanation;
}

class ChoiceExercise extends Exercise<int> {
  const ChoiceExercise(
    super.kind, {
    required this.choices,
    required this.answer,
    required this.solution,
    this.prompt,
    this.hint,
    this.speech,
    this.promptSpeech,
    this.promptWord,
    super.item,
    super.spoken,
  });

  /// The id of the word the prompt means, if it is English.
  final String? promptWord;

  /// Null for listening questions, where [speech] is the prompt.
  final String? prompt;
  final String? hint;
  final String? speech;

  /// Said when the prompt is tapped, unless its reading is the question.
  final String? promptSpeech;
  final List<Choice> choices;
  final int answer;
  final String solution;

  @override
  Grade grade(int answer) => Grade(
    isCorrect: answer == this.answer,
    solution: solution,
    explanation: answer == this.answer
        ? null
        : 'You chose: ${choices[answer].explanation}',
  );
}

/// Finding pairs is its own correction, so slips are not asked again.
class MatchExercise extends Exercise<int> {
  const MatchExercise({
    required this.pairs,
    required this.rightOrder,
    required this.speech,
    this.matchesReadings = false,
  }) : super(ExerciseKind.match);

  final List<(String japanese, String meaning)> pairs;

  /// The order meanings are shown in, as indexes into [pairs].
  final List<int> rightOrder;

  /// What to say aloud for each of [pairs].
  final List<String> speech;

  /// Whether the pairs are characters and their sounds, so that hearing one
  /// before it is matched would give it away.
  final bool matchesReadings;

  /// The answer is how many wrong pairs were tried on the way.
  @override
  Grade grade(int slips) => Grade(
    isCorrect: slips == 0,
    solution: 'All ${pairs.length} pairs found.',
    explanation: switch (slips) {
      0 => null,
      1 => 'One wrong try along the way.',
      _ => '$slips wrong tries along the way.',
    },
    askAgain: false,
    missTitle: 'All matched',
  );
}

/// Building a sentence from tiles, in Japanese or in English.
class TileExercise extends Exercise<List<String>> {
  const TileExercise(
    super.kind, {
    required this.prompt,
    required this.tiles,
    required this.accepted,
    required this.solution,
    this.hint,
    this.tip,
    this.promptSpeech,
    this.tilesSpeak = false,
    super.item,
    super.spoken,
  });

  final String prompt;
  final String? hint;
  final List<String> tiles;

  /// Decides whether an order is right: often more than one is.
  final bool Function(List<String> tiles) accepted;
  final String solution;

  /// Said when the prompt is tapped, if it is Japanese.
  final String? promptSpeech;

  /// Whether the tiles are Japanese and are said when placed.
  final bool tilesSpeak;

  /// Grammar advice for a wrong order, if there is any to give.
  final String? Function(List<String> tiles)? tip;

  @override
  Grade grade(List<String> answer) {
    final isCorrect = accepted(answer);
    return Grade(
      isCorrect: isCorrect,
      solution: solution,
      explanation: isCorrect ? null : tip?.call(answer),
    );
  }
}

class TypeExercise extends Exercise<String> {
  const TypeExercise({
    required this.prompt,
    required this.readings,
    required this.solution,
    this.hint,
    super.item,
    super.spoken,
    ExerciseKind kind = ExerciseKind.type,
  }) : super(kind);

  final String prompt;
  final String? hint;
  final List<String> readings;
  final String solution;

  /// Not when the question is about reading kana: that would only copy it.
  bool get acceptsKana => readings.any((r) => r.contains(RegExp('[ぁ-ヶ]')));

  @override
  Grade grade(String answer) {
    final isCorrect = readings.any((reading) => sameReading(answer, reading));
    return Grade(
      isCorrect: isCorrect,
      solution: solution,
      explanation: isCorrect ? null : 'You typed: ${answer.trim()}',
    );
  }
}

/// Learners judge themselves: the answer is whether they knew it.
class Flashcard extends Exercise<bool> {
  const Flashcard({required this.introduction, required super.item})
    : super(ExerciseKind.flashcard);

  final Introduction introduction;

  @override
  Grade grade(bool knew) =>
      Grade(isCorrect: knew, solution: introduction.meaning);
}

/// Writing a character. Each stroke is judged as it is drawn, so what is left
/// to grade is how many slips there were: wrong tries and requests for help.
class WritingExercise extends Exercise<int> {
  const WritingExercise({
    required this.character,
    required this.prompt,
    required this.strokes,
    required this.showOutline,
    required this.solution,
    super.item,
    super.spoken,
  }) : super(ExerciseKind.write);

  /// Null when there are no strokes for the character.
  static WritingExercise? forKanji(
    Kanji kanji,
    List<Stroke>? strokes, {
    required bool showOutline,
  }) => strokes == null
      ? null
      : WritingExercise(
          character: kanji.character,
          prompt: kanji.meaning,
          strokes: strokes,
          showOutline: showOutline,
          item: kanji.reviewId,
          spoken: kanji.words.first.speech,
          solution:
              '${kanji.character} means "${kanji.meaning}" and has '
              '${_count(strokes.length)}.',
        );

  static WritingExercise? forKana(
    Kana kana,
    List<Stroke>? strokes, {
    required bool showOutline,
  }) => strokes == null
      ? null
      : WritingExercise(
          character: kana.character,
          prompt: kana.romaji,
          strokes: strokes,
          showOutline: showOutline,
          item: kana.reviewId,
          spoken: kana.character,
          solution:
              '${kana.character} is read "${kana.romaji}" and has '
              '${_count(strokes.length)}.',
        );

  static String _count(int strokes) =>
      strokes == 1 ? '1 stroke' : '$strokes strokes';

  final String character;

  /// What to write, without giving the character away.
  final String prompt;
  final List<Stroke> strokes;

  /// Whether a faint outline can be traced, as when first learning it.
  final bool showOutline;
  final String solution;

  /// A slip or two is normal with a finger or a mouse.
  int get allowedMisses => strokes.length < 4 ? 1 : 2;

  @override
  Grade grade(int misses) => Grade(
    isCorrect: misses <= allowedMisses,
    solution: solution,
    explanation: misses == 0
        ? null
        : '${misses == 1 ? 'One slip' : '$misses slips'} along the way. '
              'Watch the order and the direction.',
    // The help along the way was already the correction.
    askAgain: false,
    missTitle: 'Keep practicing',
  );
}
