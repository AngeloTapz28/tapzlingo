import '../../../core/utils/local_date.dart';

enum Stage {
  hiragana('Hiragana'),
  katakana('Katakana'),
  words('Words'),
  grammar('Grammar'),
  kanji('Kanji'),
  conversations('Conversations');

  const Stage(this.label);
  final String label;
}

enum KanaKind {
  basic('Basic characters'),
  voiced('Voiced sounds'),
  combined('Combined sounds');

  const KanaKind(this.label);
  final String label;
}

class Kana {
  const Kana(this.character, this.romaji);

  final String character;
  final String romaji;

  String get reviewId => 'kana:$character';

  /// Characters with the two small strokes, or the small circle.
  static const voicedCharacters =
      'がぎぐげござじずぜぞだぢづでどばびぶべぼぱぴぷぺぽ'
      'ガギグゲゴザジズゼゾダヂヅデドバビブベボパピプペポ';

  /// Pairs such as きゃ count as one character: they are one sound.
  KanaKind get kind => character.length > 1
      ? KanaKind.combined
      : voicedCharacters.contains(character)
      ? KanaKind.voiced
      : KanaKind.basic;
}

class Example {
  const Example({
    required this.japanese,
    required this.reading,
    required this.romaji,
    required this.english,
  });

  final String japanese;
  final String reading;
  final String romaji;
  final String english;

  /// Sentences already written in kana do not need their reading repeated.
  bool get needsReading => reading.replaceAll(' ', '') != japanese;
}

class Word {
  const Word({
    required this.id,
    required this.japanese,
    required this.reading,
    required this.romaji,
    required this.english,
    this.example,
  });

  final String id;
  final String japanese;

  /// Kana only, with spaces between words.
  final String reading;
  final String romaji;
  final String english;
  final Example? example;

  String get reviewId => 'word:$id';

  /// What to say aloud. Kana, so that no reading has to be guessed.
  String get speech => reading.replaceAll(' ', '');

  /// Words already written in kana do not need their reading repeated.
  bool get needsReading => reading.replaceAll(' ', '') != japanese;
}

/// One sentence from a grammar lesson or a conversation, with a gap to ask
/// about.
class GrammarSentence {
  const GrammarSentence({
    required this.id,
    required this.text,
    required this.gap,
    required this.wrong,
    this.meanings = const {},
    this.topic = 'grammar',
  });

  /// Reads the stored form, where a wrong word may come with its meaning:
  /// "みぎ=right".
  factory GrammarSentence.stored({
    required String id,
    required Example text,
    required int gap,
    required String wrong,
    required String topic,
  }) {
    final words = [for (final entry in wrong.split(',')) entry.split('=')];
    return GrammarSentence(
      id: id,
      text: text,
      gap: gap,
      topic: topic,
      wrong: [for (final word in words) word.first],
      meanings: {
        for (final word in words)
          if (word.length > 1) word.first: word.last,
      },
    );
  }

  final String id;
  final Example text;

  /// Which word of the spaced reading to leave out.
  final int gap;

  /// Words that are clearly wrong there. Chosen by hand, because particles
  /// often overlap: は can be right where が is.
  final List<String> wrong;

  /// What some of the wrong words mean.
  final Map<String, String> meanings;

  /// Which kind of lesson it belongs to, as used in review ids.
  final String topic;

  String get reviewId => '$topic:$id';
}

/// A word or phrase to put into another form.
class GrammarChange {
  const GrammarChange({
    required this.from,
    required this.to,
    required this.romaji,
    required this.english,
    this.also = const [],
  });

  final String from;
  final String to;
  final String romaji;

  /// What [to] means.
  final String english;

  /// Other answers that are just as right.
  final List<String> also;
}

/// A word that shows a kanji in use.
class KanjiWord {
  const KanjiWord({
    required this.japanese,
    required this.reading,
    required this.romaji,
    required this.english,
  });

  final String japanese;
  final String reading;
  final String romaji;
  final String english;

  String get speech => reading;
}

class Kanji {
  const Kanji({
    required this.character,
    required this.meaning,
    required this.on,
    required this.kun,
    required this.level,
    required this.words,
  });

  final String character;
  final String meaning;

  /// Readings that came from Chinese, in katakana, and native ones, in
  /// hiragana. Either list may be empty.
  final List<String> on;
  final List<String> kun;

  /// The JLPT level that usually teaches it, such as "N5".
  final String level;
  final List<KanjiWord> words;

  String get reviewId => 'kanji:$character';
  String get shortMeaning => meaning.split(',').first;

  String get readings => [
    if (on.isNotEmpty) 'On: ${on.join('、')}',
    if (kun.isNotEmpty) 'Kun: ${kun.join('、')}',
  ].join('   ');
}

/// Something a lesson explains before asking about it.
abstract interface class TeachingPoint {
  /// The character or small word it is about.
  String get symbol;
  String get pattern;
  String get meaning;
  String get explanation;
}

/// How something is written, and how that is read.
class Spelling {
  const Spelling(this.japanese, this.romaji);

  final String japanese;
  final String romaji;
}

/// A word that is only right with its silent beat or long vowel.
class SoundWord {
  const SoundWord({
    required this.id,
    required this.spelling,
    required this.english,
    required this.wrong,
  });

  final String id;
  final Spelling spelling;
  final String english;

  /// Misspellings a learner has to tell apart. None sounds like the word.
  final List<Spelling> wrong;

  String get japanese => spelling.japanese;
  String get romaji => spelling.romaji;
  String get reviewId => 'sound:$id';
}

/// Small っ and long ー: marks that have no sound of their own, so they can
/// only be learned inside words.
class SoundPoint implements TeachingPoint {
  const SoundPoint({
    required this.symbol,
    required this.pattern,
    required this.meaning,
    required this.explanation,
    required this.words,
  });

  @override
  final String symbol;
  @override
  final String pattern;
  @override
  final String meaning;
  @override
  final String explanation;
  final List<SoundWord> words;
}

class GrammarPoint implements TeachingPoint {
  const GrammarPoint({
    required this.symbol,
    required this.pattern,
    required this.meaning,
    required this.explanation,
    required this.sentences,
    this.changes = const [],
  });

  @override
  final String symbol;
  @override
  final String pattern;
  @override
  final String meaning;
  @override
  final String explanation;
  final List<GrammarSentence> sentences;
  final List<GrammarChange> changes;
}

class DialogueLine {
  const DialogueLine({required this.isLearner, required this.sentence});

  /// Whether the learner says it, rather than the other person.
  final bool isLearner;
  final GrammarSentence sentence;
}

class Dialogue {
  const Dialogue({
    required this.partner,
    required this.scene,
    required this.lines,
  });

  /// Who the learner talks to.
  final String partner;
  final String scene;
  final List<DialogueLine> lines;
}

/// A character or word from a finished lesson.
class LearnedItem {
  const LearnedItem(this.japanese, this.meaning, {required this.speech});

  final String japanese;
  final String meaning;

  /// What to say aloud, in kana.
  final String speech;

  /// The meaning without its notes: "Four (also shi)" becomes "Four".
  String get shortMeaning => shortened(meaning);

  static String shortened(String meaning) =>
      meaning.split(RegExp(r' \(|;')).first;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.xpReward,
    required this.isComplete,
    this.finishedOn,
    this.icon,
    this.kana = const [],
    this.words = const [],
    this.grammar,
    this.kanji = const [],
    this.dialogue,
    this.sound,
  });

  final String id;

  /// Position in the whole course, starting at 1.
  final int number;
  final String title;
  final String subtitle;
  final int xpReward;
  final bool isComplete;

  /// The first day it was finished, or null before that.
  final LocalDate? finishedOn;

  /// Set for word lessons, which have no single character to show.
  final String? icon;

  /// A lesson teaches kana, a sound mark, words, a grammar point, kanji or a
  /// conversation: only one of them.
  final List<Kana> kana;
  final List<Word> words;
  final GrammarPoint? grammar;
  final List<Kanji> kanji;
  final Dialogue? dialogue;
  final SoundPoint? sound;

  /// The sentences of a grammar lesson or a conversation.
  List<GrammarSentence> get sentences =>
      grammar?.sentences ??
      [
        for (final line in dialogue?.lines ?? const <DialogueLine>[])
          line.sentence,
      ];

  /// A taste of the lesson for the home screen.
  String get preview => grammar != null
      ? grammar!.pattern
      : dialogue != null
      ? dialogue!.lines.first.sentence.text.japanese
      : kanji.isNotEmpty
      ? kanji.map((k) => k.character).join(' ')
      : sound != null
      ? sound!.words.take(3).map((word) => word.japanese).join('、')
      : kana.isNotEmpty
      ? kana.map((k) => k.character).join(' ')
      : words.take(3).map((word) => word.japanese).join('、');
}

class CourseUnit {
  const CourseUnit({
    required this.id,
    required this.number,
    required this.stage,
    required this.title,
    required this.subtitle,
    required this.lessons,
  });

  final String id;
  final int number;
  final Stage stage;
  final String title;
  final String subtitle;
  final List<Lesson> lessons;

  int get completed => lessons.where((lesson) => lesson.isComplete).length;

  bool get isComplete => completed == lessons.length;

  /// The day the last of its lessons was finished, or null before that.
  LocalDate? get finishedOn {
    if (!isComplete) return null;
    final days = [for (final lesson in lessons) ?lesson.finishedOn?.iso]
      ..sort();
    return days.isEmpty ? null : LocalDate.parse(days.last);
  }
}

class Course {
  const Course({required this.title, required this.units});

  final String title;
  final List<CourseUnit> units;

  List<Lesson> get lessons => [for (final unit in units) ...unit.lessons];

  int get completed => lessons.where((lesson) => lesson.isComplete).length;

  double get progress => lessons.isEmpty ? 0 : completed / lessons.length;

  /// The first lesson not finished yet, or null when the course is done.
  Lesson? get current {
    for (final lesson in lessons) {
      if (!lesson.isComplete) return lesson;
    }
    return null;
  }

  CourseUnit get currentUnit => units.firstWhere(
    (unit) => unit.completed < unit.lessons.length,
    orElse: () => units.last,
  );

  List<CourseUnit> unitsIn(Stage stage) => [
    for (final unit in units)
      if (unit.stage == stage) unit,
  ];

  List<Lesson> upcoming(int count) => lessons
      .where((lesson) => !lesson.isComplete)
      .skip(1)
      .take(count)
      .toList();

  Lesson? lessonById(String id) {
    for (final lesson in lessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }
}
