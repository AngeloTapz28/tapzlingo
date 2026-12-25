import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/stories/presentation/widgets/story_panel_view.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  Future<int> xp(WidgetTester tester) async => (await tester.runAsync(
    () => progressAt(db, testNow).watchTotalXp().first,
  ))!;

  Future<void> choose(WidgetTester tester, String answer) async {
    await tester.ensureVisible(find.text(answer));
    await tester.pump();
    await tester.tap(find.text(answer));
    await settle(tester);
  }

  Future<void> readToQuestions(WidgetTester tester) async {
    final robot = LessonRobot(tester);
    for (var i = 0; i < 7; i++) {
      await robot.press('Next');
    }
    expect(find.byType(StoryPanelView), findsNWidgets(8));
    await robot.press('Two questions');
  }

  testWidgets('a story is read, understood and rewarded', (tester) async {
    final speech = FakeSpeech(available: true);
    await pumpApp(tester, db, size: const Size(390, 844), speech: speech);
    final robot = LessonRobot(tester);
    robot.router.go('/learn');
    await settle(tester);
    await tester.tap(find.text('Stories'));
    await settle(tester);
    await tester.tap(find.text('A friend in the snow'));
    await settle(tester);

    expect(find.byType(StoryPanelView), findsOneWidget);
    expect(speech.spoken, isEmpty, reason: 'nothing talks uninvited');
    await robot.press('Next');
    expect(find.byType(StoryPanelView), findsNWidgets(2));
    expect(speech.spoken.last, 'おはようございます。雪ですね。');
    // The new picture is brought into view.
    expect(find.text('おはようございます。雪ですね。').hitTestable(), findsOneWidget);

    expect(find.text('Good morning, Teacher.'), findsOneWidget);
    await tester.tap(find.byTooltip('Hide the English'));
    await tester.pump();
    expect(find.text('Good morning, Teacher.'), findsNothing);

    for (var i = 0; i < 6; i++) {
      await robot.press('Next');
    }
    await robot.press('Two questions');
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'))
          .onPressed,
      isNull,
    );
    await choose(tester, 'Rain');
    expect(find.text('Not quite. It was: Snow'), findsOneWidget);
    await robot.press('Continue');
    await choose(tester, 'Tea');
    expect(find.text('Correct!'), findsOneWidget);
    final before = await xp(tester);
    await robot.press('Continue');
    expect(find.text('おしまい'), findsOneWidget);
    expect(
      find.text('You read “A friend in the snow”. +10 XP'),
      findsOneWidget,
    );
    expect(await xp(tester), greaterThanOrEqualTo(before + 10));
    await robot.press('More stories');
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    // Reading it again is worth half.
    unawaited(robot.router.push('/story/snow'));
    await settle(tester);
    await readToQuestions(tester);
    await choose(tester, 'Snow');
    await robot.press('Continue');
    await choose(tester, 'Tea');
    await robot.press('Continue');
    expect(find.text('You read “A friend in the snow”. +5 XP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each new picture is brought into a low window', (tester) async {
    await pumpApp(tester, db, size: const Size(646, 404));
    final robot = LessonRobot(tester);
    unawaited(robot.router.push('/story/snow'));
    await settle(tester);
    for (var i = 1; i < 8; i++) {
      await robot.press('Next');
      final panel = tester.getRect(find.byType(StoryPanelView).at(i));
      final view = tester.getRect(find.byType(SingleChildScrollView).last);
      // From the top, as that is where the words are.
      expect(
        panel.top,
        inInclusiveRange(view.top, view.top + 40),
        reason: '$i',
      );
    }
  });

  testWidgets('fits a small phone with large letters', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, db, size: const Size(320, 640));
    final robot = LessonRobot(tester);
    for (final path in ['/learn/stories', '/learn/travel-book']) {
      robot.router.go(path);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: path);
    }
    unawaited(robot.router.push('/story/train'));
    await settle(tester);
    await readToQuestions(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a wrong link leads back to the stories', (tester) async {
    await pumpApp(tester, db);
    LessonRobot(tester).router.go('/story/nope');
    await settle(tester);
    expect(find.text('Story not found'), findsOneWidget);
    await tester.tap(find.text('All stories'));
    await settle(tester);
    expect(find.text('The wrong train'), findsOneWidget);
  });
}
