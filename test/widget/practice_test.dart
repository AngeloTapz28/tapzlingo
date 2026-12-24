import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/lesson/domain/exercise.dart';
import 'package:tapzlingo/features/lesson/domain/lesson_session.dart';
import 'package:tapzlingo/features/practice/domain/practice_book.dart';

import 'package:tapzlingo/features/practice/presentation/widgets/memory_card.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  /// Three character lessons, one word lesson, and one mistake.
  Future<void> openWithProgress(
    WidgetTester tester, {
    Size size = const Size(1440, 900),
    bool canSpeak = true,
  }) async {
    await tester.runAsync(() async {
      await seed(db);
      await seedProgress(db);
      final progress = progressAt(
        db,
        testNow.subtract(const Duration(days: 1)),
      );
      for (final id in [
        'kata-a',
        'words-animals-1',
        'hira-small-tsu',
        'grammar-ga',
        'kanji-week-1',
        'talk-plans',
      ]) {
        await progress.recordLessonCompletion(
          lessonId: id,
          xp: 10,
          accuracy: 0.5,
          results: {'kana:ア': false},
        );
      }
    });
    await pumpApp(
      tester,
      db,
      size: size,
      speech: FakeSpeech(available: canSpeak),
    );
  }

  Future<int> xp() async {
    final rows = await db.select(db.xpTransactions).get();
    return rows.fold<int>(0, (sum, row) => sum + row.amount);
  }

  Future<ReviewRow> review(String id) => (db.select(
    db.reviewSchedules,
  )..where((row) => row.itemId.equals(id))).getSingle();

  testWidgets('with nothing learned, practice points to lessons', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await tester.tap(find.text('Practice'));
    await settle(tester);
    expect(find.text('Finish a lesson first'), findsOneWidget);
    await tester.tap(find.text('See lessons'));
    await settle(tester);
    expect(find.text('Unit 1: First day of class'), findsOneWidget);
  });

  testWidgets('a finished lesson opens practice for the next day', (
    tester,
  ) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playToEnd();
    await tester.tap(find.text('Back to home'));
    await settle(tester);
    expect(find.textContaining('ready to review'), findsNothing);
    await tester.tap(find.text('Practice'));
    await settle(tester);
    expect(find.text('All caught up!'), findsOneWidget);
    final bar = find.descendant(
      of: find.byType(MemoryCard),
      matching: find.byType(ColoredBox),
    );
    expect(tester.getSize(bar.first).height, 14);
    expect(
      find.text('Your next review is tomorrow, with 5 items.'),
      findsOneWidget,
    );
  });

  for (final mode in PracticeMode.values) {
    testWidgets('${mode.name} plays to the end and saves', (tester) async {
      await openWithProgress(tester);
      final before = await xp();
      final robot = LessonRobot(tester);
      await robot.openPractice(mode);
      final size = robot.session.queue.length;
      expect(size, inInclusiveRange(1, mode.size));
      if (mode == PracticeMode.listening) {
        expect(find.text("I can't listen now"), findsNothing);
      }
      // The first answer is wrong, and has to come back.
      final first = robot.session.current as Exercise;
      await robot.step(correct: false);
      // Writing helps along the way, so it is not asked again.
      final comesBack = first is! WritingExercise;
      expect(robot.session.queue, hasLength(comesBack ? size : size - 1));
      await robot.playToEnd();
      expect(find.text('Practice finished!'), findsOneWidget);
      expect(await xp(), greaterThan(before));
      expect((await review(first.item!)).isMissed, isTrue);
      await tester.tap(find.text('More practice'));
      await settle(tester);
      expect(find.text('Your memory'), findsOneWidget);
    });
  }

  testWidgets('home shows due reviews and starts them', (tester) async {
    await openWithProgress(tester);
    expect(find.textContaining('items ready to review'), findsOneWidget);
    await tester.tap(find.text('Review'));
    await settle(tester);
    final robot = LessonRobot.practising(tester, PracticeMode.review);
    expect(robot.session.queue, hasLength(10));
  });

  testWidgets('fixing a mistake empties the mistake list', (tester) async {
    await openWithProgress(tester);
    final robot = LessonRobot(tester);
    await robot.openPractice(PracticeMode.mistakes);
    await robot.playToEnd();
    expect(find.text('Perfect practice!'), findsOneWidget);
    await tester.tap(find.text('More practice'));
    await settle(tester);
    expect(find.text('No mistakes to fix'), findsOneWidget);
    // A link to it now explains itself instead of opening an empty session.
    await robot.openPractice(PracticeMode.mistakes);
    expect(find.text('Nothing to practice here'), findsOneWidget);
  });

  testWidgets('without a Japanese voice, listening is closed', (tester) async {
    await openWithProgress(tester, canSpeak: false);
    await tester.tap(find.text('Practice'));
    await settle(tester);
    expect(find.text('Needs a Japanese voice. See Settings'), findsOneWidget);
    await tester.tap(find.text('Listening'));
    await settle(tester);
    expect(find.text('What do you hear?'), findsNothing);
  });

  testWidgets('flashcards work by keyboard and by swiping', (tester) async {
    await openWithProgress(tester);
    final robot = LessonRobot(tester);
    await robot.openPractice(PracticeMode.flashcards);
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await settle(tester);
    }

    // Arrows do nothing until the answer is showing.
    await press(LogicalKeyboardKey.arrowRight);
    expect(robot.session.answered, isEmpty);
    await press(LogicalKeyboardKey.space);
    expect(find.text('I knew it'), findsOneWidget);
    await press(LogicalKeyboardKey.arrowRight);
    expect(robot.session.firstTryCorrect, 1);
    await press(LogicalKeyboardKey.enter);
    await press(LogicalKeyboardKey.arrowLeft);
    expect((robot.session.firstTries, robot.session.missed.length), (2, 1));

    Finder card() =>
        find.text((robot.session.current as Flashcard).introduction.japanese);
    await tester.tap(card());
    await settle(tester);
    // A short drag springs back.
    await tester.drag(card(), const Offset(50, 0));
    await settle(tester);
    expect(robot.session.firstTries, 2);
    await tester.drag(card(), const Offset(220, 0));
    await settle(tester);
    expect((robot.session.firstTries, robot.session.firstTryCorrect), (3, 2));
  });

  testWidgets('leaving early keeps the answers but earns nothing', (
    tester,
  ) async {
    await openWithProgress(tester);
    final before = await xp();
    final robot = LessonRobot(tester);
    await robot.openPractice(PracticeMode.hiragana);
    final item = (robot.session.current as Exercise).item!;
    await robot.step(correct: false);
    await tester.tap(find.byTooltip('Leave lesson'));
    await settle(tester);
    expect(find.text('Stop practicing?'), findsOneWidget);
    await tester.tap(find.text('Leave'));
    await settle(tester);
    expect(find.text('Start learning'), findsNothing);
    expect((await review(item)).isMissed, isTrue);
    expect(await xp(), before);
  });

  testWidgets('practice never uses hearts', (tester) async {
    await tester.runAsync(() async {
      await seed(db);
      await seedProgress(db);
      await db
          .into(db.settings)
          .insert(
            SettingsCompanion.insert(
              key: 'hearts',
              value: 'true',
              updatedAt: testNow,
            ),
          );
    });
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.openPractice(PracticeMode.hiragana);
    expect(robot.session.hearts, isNull);
  });

  testWidgets('an unknown practice link opens the practice page', (
    tester,
  ) async {
    await openWithProgress(tester);
    LessonRobot(tester).router.go('/review/nothing');
    await settle(tester);
    expect(find.text('Your memory'), findsOneWidget);
  });

  for (final size in const [Size(320, 640), Size(820, 1180)]) {
    testWidgets('no overflow at $size with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openWithProgress(tester, size: size);
      final robot = LessonRobot(tester);
      robot.router.go('/practice');
      await settle(tester);
      for (final mode in [PracticeMode.flashcards, PracticeMode.words]) {
        await robot.openPractice(mode);
        while (robot.session.phase == SessionPhase.asking) {
          await robot.step();
        }
        await settle(tester);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
