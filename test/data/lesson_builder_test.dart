import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/features/learn/data/drift_curriculum_repository.dart';
import 'package:tapzlingo/features/learn/domain/course.dart';
import 'package:tapzlingo/features/lesson/domain/exercise.dart';
import 'package:tapzlingo/features/lesson/domain/lesson_builder.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';

/// Builds every real lesson many times over and checks that each question can
/// be answered, has one right answer, and marks answers correctly.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Course course;

  setUpAll(() async {
    final db = memoryDatabase();
    await seed(db);
    course = await DriftCurriculumRepository(
      db,
      rootBundle,
      () => testNow,
    ).watchCourse().first;
    await db.close();
  });

  Iterable<(Lesson, List<LessonStep>)> everyLesson(bool canListen) sync* {
    for (final lesson in course.lessons) {
      for (var seed = 0; seed < 25; seed++) {
        yield (
          lesson,
          LessonBuilder(
            course: course,
            lesson: lesson,
            random: Random(seed),
            canSay: (_) => canListen,
            strokesOf: (character) => strokeBook[character],
          ).build(),
        );
      }
    }
  }

  for (final canListen in [true, false]) {
    test('every question works, ${canListen ? 'with' : 'without'} sound', () {
      final kinds = <ExerciseKind>{};
      for (final (lesson, steps) in everyLesson(canListen)) {
        final exercises = steps.whereType<Exercise<dynamic>>().toList();
        expect(exercises.length, inInclusiveRange(5, 14), reason: lesson.id);
        for (final exercise in exercises) {
          kinds.add(exercise.kind);
          final reason = '${lesson.id} ${exercise.kind}';
          switch (exercise) {
            case ChoiceExercise():
              final labels = exercise.choices.map((c) => c.label).toList();
              expect(labels.toSet(), hasLength(labels.length), reason: reason);
              expect(labels.length, inInclusiveRange(3, 4), reason: reason);
              for (var i = 0; i < labels.length; i++) {
                expect(
                  exercise.grade(i).isCorrect,
                  i == exercise.answer,
                  reason: reason,
                );
              }
              if (exercise.kind == ExerciseKind.fillBlank) {
                expect(exercise.prompt, contains('＿＿'));
              }
              if (exercise.kind == ExerciseKind.listen) {
                expect(['を', 'ヲ'], isNot(contains(exercise.speech)));
              }
            case MatchExercise():
              final meanings = exercise.pairs.map((pair) => pair.$2);
              expect(meanings.toSet(), hasLength(exercise.pairs.length));
              expect(exercise.rightOrder.toSet(), hasLength(meanings.length));
            case TileExercise():
              final right = solutionTiles(exercise);
              expect(exercise.grade(right).isCorrect, isTrue, reason: reason);
              expect(
                exercise.grade(right.sublist(1)).isCorrect,
                isFalse,
                reason: reason,
              );
              expect(
                exercise.grade(exercise.tiles).isCorrect,
                isFalse,
                reason: '$reason starts solved',
              );
              final available = [...exercise.tiles];
              for (final tile in right) {
                expect(available.remove(tile), isTrue, reason: '$reason $tile');
              }
            case WritingExercise():
              expect(exercise.strokes, isNotEmpty);
              expect(exercise.prompt, isNot(contains(exercise.character)));
              expect(exercise.showOutline, isTrue);
              expect(exercise.grade(0).isCorrect, isTrue);
              expect(
                exercise.grade(exercise.allowedMisses + 1).isCorrect,
                isFalse,
              );
            case Flashcard():
              fail('Lessons have no flashcards');
            case TypeExercise():
              for (final reading in exercise.readings) {
                expect(exercise.grade(reading).isCorrect, isTrue);
              }
              expect(exercise.grade('zzz').isCorrect, isFalse);
          }
        }
      }
      expect(kinds, {
        for (final kind in ExerciseKind.values)
          if (kind != ExerciseKind.flashcard &&
              (canListen || kind != ExerciseKind.listen))
            kind,
      });
    });
  }

  test('hearing a word by tapping it never gives the answer away', () {
    final heard = <ExerciseKind>{};
    for (final (lesson, steps) in everyLesson(true)) {
      for (final step in steps) {
        final reason = '${lesson.id} $step';
        switch (step) {
          case ChoiceExercise(:final kind, :final choices, :final promptSpeech):
            final said = choices.map((choice) => choice.speech).nonNulls;
            if (said.isNotEmpty || promptSpeech != null) heard.add(kind);
            // These ask which spelling makes a sound.
            if (kind
                case ExerciseKind.pickCharacter ||
                    ExerciseKind.listen ||
                    ExerciseKind.spell) {
              expect([...said, ?promptSpeech], isEmpty, reason: reason);
            }
            // These ask for the sound of a character, word or mark.
            if (lesson.kana.isNotEmpty || lesson.sound != null) {
              expect([...said, ?promptSpeech], isEmpty, reason: reason);
            }
            if (lesson.kanji.isNotEmpty) {
              expect(promptSpeech, isNull, reason: reason);
            }
            if (kind == ExerciseKind.fillBlank) {
              expect(said, hasLength(choices.length), reason: reason);
            }
          case MatchExercise():
            heard.add(step.kind);
            expect(step.speech, hasLength(step.pairs.length), reason: reason);
            expect(
              step.matchesReadings,
              lesson.kana.isNotEmpty,
              reason: reason,
            );
          case TileExercise():
            heard.add(step.kind);
            expect(step.tilesSpeak, step.promptSpeech == null, reason: reason);
          default:
        }
      }
    }
    expect(heard, {
      ExerciseKind.multipleChoice,
      ExerciseKind.fillBlank,
      ExerciseKind.reply,
      ExerciseKind.match,
      ExerciseKind.arrange,
      ExerciseKind.translate,
    });
  });

  test('wrong choices were taught before, and never sound the same', () {
    final numbers = {
      for (final lesson in course.lessons)
        for (final kana in lesson.kana) kana.character: lesson.number,
    };
    final sounds = {
      for (final lesson in course.lessons)
        for (final kana in lesson.kana)
          kana.character: kana.romaji.split(' ').first,
    };
    for (final (lesson, steps) in everyLesson(true)) {
      if (lesson.kana.isEmpty) continue;
      for (final step in steps.whereType<ChoiceExercise>()) {
        // The first word of each explanation is the character itself.
        final options = [
          for (final choice in step.choices)
            choice.explanation.split(' ').first,
        ];
        for (final option in options) {
          expect(
            numbers[option],
            lessThanOrEqualTo(lesson.number),
            reason: '${lesson.id} offers $option',
          );
        }
        expect(
          options.map((option) => sounds[option]).toSet(),
          hasLength(options.length),
          reason: '${lesson.id} $options',
        );
        if (step.kind == ExerciseKind.listen) {
          expect(['ぢ', 'づ', 'ヂ', 'ヅ'], isNot(contains(step.speech)));
        }
      }
    }
  });

  test('every wrong grammar choice is explained', () {
    for (final (lesson, steps) in everyLesson(false)) {
      if (lesson.sentences.isEmpty) continue;
      for (final step in steps.whereType<ChoiceExercise>()) {
        if (step.kind != ExerciseKind.fillBlank) continue;
        for (var i = 0; i < step.choices.length; i++) {
          if (i == step.answer) continue;
          expect(
            step.grade(i).explanation,
            isNot(contains('does not fit')),
            reason: '${lesson.id} ${step.choices[i].label}',
          );
        }
      }
    }
  });

  test('sound lessons explain, then practise every word twice', () {
    for (final (lesson, steps) in everyLesson(true)) {
      final point = lesson.sound;
      if (point == null) continue;
      expect(steps.first, isA<Explanation>());
      for (final word in point.words) {
        final asked = steps.whereType<Exercise<dynamic>>().where(
          (step) => step.item == word.reviewId,
        );
        expect(asked, hasLength(2), reason: word.japanese);
      }
      for (final step in steps.whereType<ChoiceExercise>()) {
        // Every wrong choice says how it would really be read.
        for (var i = 0; i < step.choices.length; i++) {
          if (i == step.answer) continue;
          expect(step.grade(i).explanation, contains('is read'));
        }
      }
      for (final step in steps.whereType<TypeExercise>()) {
        final word = point.words.firstWhere((w) => w.reviewId == step.item);
        for (final wrong in word.wrong) {
          expect(step.grade(wrong.romaji).isCorrect, isFalse);
        }
      }
    }
  });

  test('every reply answers the line before it, and says what to say', () {
    for (final (lesson, steps) in everyLesson(false)) {
      final talk = lesson.dialogue;
      if (talk == null) continue;
      final replies = steps
          .whereType<ChoiceExercise>()
          .where((step) => step.kind == ExerciseKind.reply)
          .toList();
      expect(replies.length, inInclusiveRange(3, 4), reason: lesson.id);
      for (final step in replies) {
        final index = talk.lines.indexWhere(
          (line) => line.sentence.reviewId == step.item,
        );
        final answer = talk.lines[index];
        expect(answer.isLearner, isTrue);
        expect(step.prompt, talk.lines[index - 1].sentence.text.japanese);
        expect(step.hint, endsWith('Say: ${answer.sentence.text.english}'));
      }
    }
  });

  test('ぢ and づ accept both ways of typing them', () {
    final accepted = <String>{};
    for (final (lesson, steps) in everyLesson(false)) {
      if (lesson.id != 'hira-da') continue;
      for (final step in steps.whereType<TypeExercise>()) {
        for (final typed in ['ji', 'di', 'zu', 'du', 'da']) {
          if (step.grade(typed).isCorrect) accepted.add('${step.prompt}$typed');
        }
      }
    }
    expect(accepted, containsAll(['ぢji', 'ぢdi', 'づzu', 'づdu']));
    expect(accepted, isNot(contains('ぢzu')));
  });

  test('a word shown in kana cannot be answered by copying it', () {
    final prompts = <bool>{};
    for (final showRomaji in [true, false]) {
      for (final lesson in course.lessons.where((l) => l.words.isNotEmpty)) {
        for (var seed = 0; seed < 25; seed++) {
          final steps = LessonBuilder(
            course: course,
            lesson: lesson,
            random: Random(seed),
            canSay: (_) => false,
            showRomaji: showRomaji,
          ).build();
          for (final step in steps.whereType<TypeExercise>()) {
            final word = lesson.words.firstWhere(
              (word) => word.reviewId == step.item,
            );
            prompts.add(word.needsReading);
            expect(step.grade(step.prompt).isCorrect, isFalse);
            expect(step.grade(word.romaji).isCorrect, isTrue);
            // Kana still answers a word written with kanji.
            expect(step.grade(word.reading).isCorrect, word.needsReading);
            expect(step.acceptsKana, word.needsReading);
            // The answer shown is one that would have been accepted.
            final shown = step.solution.split('"')[1];
            expect(step.grade(shown).isCorrect, isTrue, reason: shown);
          }
        }
      }
    }
    expect(prompts, {true, false});
  });

  test('a line that is all kana is not shown twice', () {
    String plain(String text) => text.replaceAll(RegExp(r'\s'), '');
    var questions = 0;
    for (final showRomaji in [true, false]) {
      for (final lesson in course.lessons) {
        for (var seed = 0; seed < 5; seed++) {
          final steps = LessonBuilder(
            course: course,
            lesson: lesson,
            random: Random(seed),
            canSay: (_) => false,
            showRomaji: showRomaji,
          ).build();
          for (final step in steps) {
            final lines = switch (step) {
              Introduction() => [step.exampleJapanese, step.exampleReading],
              ChoiceExercise() => [step.prompt, ...?step.hint?.split('\n')],
              TileExercise() => [step.prompt, step.hint],
              _ => const <String?>[],
            }.nonNulls.where((line) => line.isNotEmpty).map(plain).toList();
            expect(lines.toSet(), hasLength(lines.length), reason: '$lines');
            if (step is Exercise && lines.isNotEmpty) questions++;
            if (step case ChoiceExercise(:final solution)) {
              final parts = RegExp(r'^(.+) \((.+)\)$').firstMatch(solution);
              if (parts != null) {
                expect(plain(parts[1]!), isNot(plain(parts[2]!)));
              }
            }
          }
        }
      }
    }
    expect(questions, greaterThan(1000));
  });

  test('everything is introduced before it is asked, on the first visit', () {
    for (final (lesson, steps) in everyLesson(false)) {
      final met = <String>{};
      if (lesson.sentences.isNotEmpty) {
        expect(
          steps.first,
          lesson.grammar != null ? isA<Explanation>() : isA<Conversation>(),
        );
        continue;
      }
      for (final step in steps) {
        if (step is Introduction) met.add(step.japanese);
        if (step is ChoiceExercise &&
            step.kind == ExerciseKind.multipleChoice &&
            met.length <
                lesson.kana.length +
                    lesson.words.length +
                    (lesson.sound?.words.length ?? 0) +
                    lesson.kanji.length) {
          expect(met, contains(step.prompt), reason: lesson.id);
        }
      }
      expect(
        met,
        hasLength(
          lesson.kana.length +
              lesson.words.length +
              (lesson.sound?.words.length ?? 0) +
              lesson.kanji.length,
        ),
      );
    }
  });
}
