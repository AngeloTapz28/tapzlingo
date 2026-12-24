import 'dart:math';

import '../../learn/domain/course.dart';
import '../../lesson/domain/exercise.dart';
import '../../lesson/domain/grammar_builder.dart';
import '../../lesson/domain/kanji_builder.dart';
import '../../lesson/domain/lesson_builder.dart';
import '../../lesson/domain/sound_builder.dart';
import '../../writing/domain/stroke.dart';
import 'practice_book.dart';

/// Turns chosen items into questions, using the same exercises as lessons.
class PracticeBuilder {
  const PracticeBuilder({
    required this.course,
    required this.random,
    required this.canSay,
    required this.strokesOf,
    this.showRomaji = true,
  });

  final Course course;
  final Random random;
  final bool Function(String japanese) canSay;
  final bool showRomaji;
  final List<Stroke>? Function(String character) strokesOf;

  List<LessonStep> build(PracticeMode mode, List<PracticeEntry> entries) {
    final used = <ExerciseKind, int>{};
    return [
      for (final (index, entry) in entries.indexed)
        _step(mode, entry, index, used),
    ];
  }

  LessonStep _step(
    PracticeMode mode,
    PracticeEntry entry,
    int index,
    Map<ExerciseKind, int> used,
  ) {
    if (mode == PracticeMode.flashcards) return _card(entry);
    if (mode == PracticeMode.writing) {
      final strokes = strokesOf(entry.character!);
      return entry.kanji != null
          ? WritingExercise.forKanji(entry.kanji!, strokes, showOutline: false)!
          : WritingExercise.forKana(entry.kana!, strokes, showOutline: false)!;
    }
    // The first question is never a listening one. If it were the only one,
    // skipping it would finish a session with nothing answered.
    final canHear = index > 0 ? canSay : (String _) => false;
    if (entry.kanji case final kanji?) {
      final builder = KanjiBuilder(
        lesson: entry.lesson,
        random: random,
        canSay: canHear,
        strokesOf: strokesOf,
      );
      return mode == PracticeMode.listening
          ? builder.hear(kanji)
          : builder.review(kanji, index);
    }
    if (entry.sound case final word?) {
      final builder = SoundBuilder(
        lesson: entry.lesson,
        random: random,
        canSay: canHear,
      );
      return mode == PracticeMode.listening
          ? builder.hear(word)
          : builder.review(word, index);
    }
    if (entry.sentence case final sentence?) {
      final builder = GrammarBuilder(
        lesson: entry.lesson,
        random: random,
        canSay: canHear,
        showRomaji: showRomaji,
      );
      return mode == PracticeMode.listening
          ? builder.hear(sentence)
          : builder.recall(sentence, index);
    }
    final builder = LessonBuilder(
      course: course,
      lesson: entry.lesson,
      random: random,
      canSay: canHear,
      showRomaji: showRomaji,
    );
    final kana = entry.kana;
    final word = entry.word;
    if (mode == PracticeMode.listening) {
      return kana != null ? builder.hearKana(kana) : builder.hearWord(word!);
    }
    return kana != null
        ? builder.reviewKana(kana, index)
        : builder.recallWord(word!, used);
  }

  Flashcard _card(PracticeEntry entry) {
    final item = entry.state.itemId;
    if (entry.sentence case final sentence?) {
      return Flashcard(
        item: item,
        introduction: GrammarBuilder.introduce(sentence),
      );
    }
    if (entry.sound case final word?) {
      return Flashcard(item: item, introduction: SoundBuilder.introduce(word));
    }
    if (entry.kanji case final kanji?) {
      return Flashcard(
        item: item,
        introduction: KanjiBuilder(
          lesson: entry.lesson,
          random: random,
          canSay: canSay,
          strokesOf: strokesOf,
        ).introduce(kanji),
      );
    }
    final builder = LessonBuilder(
      course: course,
      lesson: entry.lesson,
      random: random,
      canSay: canSay,
      strokesOf: strokesOf,
    );
    final kana = entry.kana;
    return Flashcard(
      item: item,
      introduction: kana != null
          ? builder.introduceKana(kana)
          : LessonBuilder.introduceWord(entry.word!),
    );
  }
}
