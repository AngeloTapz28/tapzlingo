import 'dart:math';

import '../../../core/utils/local_date.dart';
import '../../learn/domain/course.dart';
import 'review_state.dart';

enum PracticeMode {
  review('Daily review'),
  mistakes('Mistake review'),
  flashcards('Flashcards'),
  listening('Listening'),
  writing('Writing'),
  hiragana('Hiragana'),
  katakana('Katakana'),
  words('Words'),
  grammar('Grammar'),
  kanji('Kanji'),
  conversations('Conversations');

  const PracticeMode(this.title);
  final String title;

  int get size => this == flashcards ? 15 : 10;
}

/// One learned character, word or sentence, with its lesson and memory.
class PracticeEntry {
  const PracticeEntry({
    required this.state,
    required this.stage,
    required this.lesson,
    this.kana,
    this.word,
    this.sentence,
    this.kanji,
    this.sound,
  });

  final ReviewState state;
  final Stage stage;
  final Lesson lesson;

  /// Exactly one of these is set.
  final Kana? kana;
  final Word? word;
  final GrammarSentence? sentence;
  final Kanji? kanji;
  final SoundWord? sound;

  String get speech =>
      kana?.character ??
      word?.speech ??
      sentence?.text.japanese ??
      sound?.japanese ??
      kanji!.words.first.speech;

  /// The single character to write, if there is one.
  String? get character => kana?.character ?? kanji?.character;

  /// を sounds exactly like お, so hearing it cannot tell them apart.
  bool get _isDistinct => kana == null || !kana!.romaji.contains('(');
}

/// Everything the learner can practise.
class PracticeBook {
  const PracticeBook(this.entries);

  factory PracticeBook.from(Course course, List<ReviewState> states) {
    final byId = {for (final state in states) state.itemId: state};
    return PracticeBook([
      for (final unit in course.units)
        for (final lesson in unit.lessons)
          if (lesson.isComplete) ...[
            for (final kana in lesson.kana)
              if (byId[kana.reviewId] case final state?)
                PracticeEntry(
                  state: state,
                  stage: unit.stage,
                  lesson: lesson,
                  kana: kana,
                ),
            for (final word in lesson.words)
              if (byId[word.reviewId] case final state?)
                PracticeEntry(
                  state: state,
                  stage: unit.stage,
                  lesson: lesson,
                  word: word,
                ),
            for (final word in lesson.sound?.words ?? const <SoundWord>[])
              if (byId[word.reviewId] case final state?)
                PracticeEntry(
                  state: state,
                  stage: unit.stage,
                  lesson: lesson,
                  sound: word,
                ),
            for (final kanji in lesson.kanji)
              if (byId[kanji.reviewId] case final state?)
                PracticeEntry(
                  state: state,
                  stage: unit.stage,
                  lesson: lesson,
                  kanji: kanji,
                ),
            for (final sentence in lesson.sentences)
              if (byId[sentence.reviewId] case final state?)
                PracticeEntry(
                  state: state,
                  stage: unit.stage,
                  lesson: lesson,
                  sentence: sentence,
                ),
          ],
    ]);
  }

  final List<PracticeEntry> entries;

  int dueCount(LocalDate today) =>
      entries.where((entry) => entry.state.isDue(today)).length;

  int memoryCount(Memory memory) =>
      entries.where((entry) => entry.state.memory == memory).length;

  /// The next day with reviews, and how many there will be.
  (LocalDate, int)? nextDue(LocalDate today) {
    final later = [
      for (final entry in entries)
        if (!entry.state.isDue(today)) entry.state.dueOn,
    ]..sort();
    if (later.isEmpty) return null;
    return (later.first, later.where((day) => day == later.first).length);
  }

  /// [canSay] and [canWrite] limit listening and writing to what can be
  /// heard on this device, and what has known strokes.
  List<PracticeEntry> available(
    PracticeMode mode,
    LocalDate today, {
    required bool Function(String japanese) canSay,
    required bool Function(String character) canWrite,
  }) => [
    for (final entry in entries)
      if (switch (mode) {
        PracticeMode.review => entry.state.isDue(today),
        PracticeMode.mistakes => entry.state.isMissed,
        PracticeMode.flashcards => true,
        PracticeMode.listening => entry._isDistinct && canSay(entry.speech),
        PracticeMode.writing => switch (entry.character) {
          final character? => canWrite(character),
          null => false,
        },
        PracticeMode.hiragana => entry.stage == Stage.hiragana,
        PracticeMode.katakana => entry.stage == Stage.katakana,
        PracticeMode.words => entry.stage == Stage.words,
        PracticeMode.grammar => entry.stage == Stage.grammar,
        PracticeMode.kanji => entry.stage == Stage.kanji,
        PracticeMode.conversations => entry.stage == Stage.conversations,
      })
        entry,
  ];

  /// Chooses what a session asks: missed items first, then those due, then
  /// whatever was seen longest ago, so repeated sessions keep moving on.
  List<PracticeEntry> pick(
    PracticeMode mode,
    LocalDate today,
    Random random, {
    required bool Function(String japanese) canSay,
    required bool Function(String character) canWrite,
  }) {
    int flag(bool value) => value ? 0 : 1;
    final ranked = available(mode, today, canSay: canSay, canWrite: canWrite)
      ..shuffle(random)
      ..sort((a, b) {
        final byMissed = flag(a.state.isMissed)
            .compareTo(flag(b.state.isMissed));
        if (byMissed != 0) return byMissed;
        final byDue = flag(a.state.isDue(today))
            .compareTo(flag(b.state.isDue(today)));
        return byDue != 0 ? byDue : a.state.seenAt.compareTo(b.state.seenAt);
      });
    return ranked.take(mode.size).toList()..shuffle(random);
  }

  /// One XP for every two right answers, so short sessions cannot be farmed.
  static int xpFor(Map<String, bool> results) {
    final right = results.values.where((isCorrect) => isCorrect).length;
    return max(1, min(5, (right / 2).ceil()));
  }
}
