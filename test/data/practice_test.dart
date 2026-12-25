import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/utils/local_date.dart';
import 'package:tapzlingo/features/gamification/data/drift_attendance_repository.dart';
import 'package:tapzlingo/features/learn/data/drift_curriculum_repository.dart';
import 'package:tapzlingo/features/learn/domain/course.dart';
import 'package:tapzlingo/features/lesson/domain/exercise.dart';
import 'package:tapzlingo/features/practice/data/drift_review_repository.dart';
import 'package:tapzlingo/features/practice/domain/practice_book.dart';
import 'package:tapzlingo/features/practice/domain/practice_builder.dart';
import 'package:tapzlingo/features/practice/domain/review_state.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final today = LocalDate.from(testNow);
  late AppDatabase db;
  setUp(() async {
    db = memoryDatabase();
    await seed(db);
  });
  tearDown(() => db.close());

  DriftReviewRepository reviews([DateTime? time]) =>
      DriftReviewRepository(db, () => time ?? testNow);

  Future<Map<String, ReviewState>> states() async => {
    for (final state in await reviews().watchAll().first) state.itemId: state,
  };

  Future<void> finish(String id, {Map<String, bool> results = const {}}) =>
      progressAt(db, testNow).recordLessonCompletion(
        lessonId: id,
        xp: 10,
        accuracy: 1,
        results: results,
      );

  Future<Course> course() => DriftCurriculumRepository(
    db,
    rootBundle,
    () => testNow,
  ).watchCourse().first;

  test('finishing a lesson starts reviews for exactly its items', () async {
    await finish('hira-a', results: {'kana:あ': true, 'kana:い': false});
    final all = await states();
    expect(all.keys, {'kana:あ', 'kana:い', 'kana:う', 'kana:え', 'kana:お'});
    expect(all.values.map((s) => s.dueOn).toSet(), {today.addDays(1)});
    expect(all['kana:い']!.isMissed, isTrue);
    expect(all['kana:あ']!.isMissed, isFalse);
  });

  test('repeating a lesson keeps the schedule', () async {
    await finish('hira-a');
    await reviews(testNow.add(const Duration(days: 1)))
        .record({'kana:あ': true});
    final before = (await states())['kana:あ']!;
    expect((before.step, before.dueOn), (1, today.addDays(4)));
    await finish('hira-a', results: {'kana:あ': true});
    final after = (await states())['kana:あ']!;
    expect((after.step, after.dueOn), (1, today.addDays(4)));
  });

  test('lessons finished before reviews existed are due at once', () async {
    await finish('hira-a');
    await db.delete(db.reviewSchedules).go();
    await reviews().enrol(today);
    final book = PracticeBook.from(
      await course(),
      (await states()).values.toList(),
    );
    expect(book.dueCount(today), 5);
    // A second start changes nothing.
    await reviews().enrol(today.addDays(9));
    expect((await states()).values.map((s) => s.dueOn).toSet(), {today});
  });

  test('practice earns XP, stamps the day and counts for quests', () async {
    await finish('hira-a');
    final reward = await progressAt(
      db,
      testNow.add(const Duration(days: 1)),
    ).recordPractice(xp: 5, results: {'kana:あ': true, 'kana:い': false});
    expect((reward.lessonXp, reward.perfectBonus), (5, 0));
    final tomorrow = today.addDays(1);
    final activity = await progressAt(
      db,
      testNow,
    ).watchActivity(tomorrow).first;
    expect((activity.practices, activity.lessons), (1, 0));
    expect(activity.studyXp, 5);
    final card = await DriftAttendanceRepository(db, () => testNow).load();
    expect(card.streakOn(tomorrow).length, 2);
    final all = await states();
    expect((all['kana:あ']!.step, all['kana:い']!.isMissed), (1, true));
  });

  test('practice is saved completely or not at all', () async {
    await finish('hira-a');
    final xp = await progressAt(db, testNow).watchTotalXp().first;
    await db.customStatement('DROP TABLE review_schedules');
    await expectLater(
      progressAt(db, testNow).recordPractice(xp: 5, results: {'kana:あ': true}),
      throwsA(anything),
    );
    expect(await progressAt(db, testNow).watchTotalXp().first, xp);
  });

  test('every item makes a working question in every mode', () async {
    for (final lesson in await db.select(db.lessons).get()) {
      await finish(lesson.id);
    }
    await reviews().record({for (final id in (await states()).keys) id: false});
    final full = await course();
    final book = PracticeBook.from(full, (await states()).values.toList());
    expect(book.entries, hasLength(208 + 187 + 72 + 60 + 112 + 18));
    final day = today.addDays(1);
    for (final mode in PracticeMode.values) {
      for (final canListen in [true, false]) {
        if (mode == PracticeMode.listening && !canListen) continue;
        final entries = book.available(
          mode,
          day,
          canSay: (_) => true,
          canWrite: strokeBook.containsKey,
        );
        expect(entries, isNotEmpty, reason: mode.name);
        final steps = PracticeBuilder(
          course: full,
          random: Random(3),
          canSay: (_) => canListen,
          strokesOf: (character) => strokeBook[character],
        ).build(mode, entries);
        expect(steps, hasLength(entries.length));
        for (final (index, step) in steps.indexed) {
          final reason = '${mode.name} ${entries[index].state.itemId}';
          final exercise = step as Exercise<dynamic>;
          expect(exercise.item, entries[index].state.itemId, reason: reason);
          if (mode == PracticeMode.writing) {
            expect(exercise.kind, ExerciseKind.write, reason: reason);
            expect((exercise as WritingExercise).showOutline, isFalse);
          }
          if (mode == PracticeMode.listening) {
            expect(exercise.kind, ExerciseKind.listen, reason: reason);
          } else if (index == 0 || !canListen) {
            expect(exercise.kind, isNot(ExerciseKind.listen), reason: reason);
          }
          final correct = switch (exercise) {
            ChoiceExercise() => exercise.grade(exercise.answer),
            TileExercise() => exercise.grade(solutionTiles(exercise)),
            TypeExercise() => exercise.grade(exercise.readings.first),
            Flashcard() => exercise.grade(true),
            WritingExercise() => exercise.grade(0),
            MatchExercise() => fail('Practice has no matching'),
          };
          expect(correct.isCorrect, isTrue, reason: reason);
        }
      }
    }
  });
}
