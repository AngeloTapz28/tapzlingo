import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  Future<void> prepare(
    WidgetTester tester,
    Future<void> Function() work,
  ) async => tester.runAsync(() async {
    await seed(db);
    await work();
  });

  testWidgets('finishing lessons shows bonuses, quests and a new level', (
    tester,
  ) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playToEnd();
    expect(find.text('No mistakes'), findsOneWidget);
    expect(find.text('Homework: Finish a perfect lesson'), findsOneWidget);
    expect(find.text('Achievement: First lesson'), findsOneWidget);
    expect(find.textContaining('You reached level'), findsNothing);

    await tester.tap(find.text('Next lesson'));
    await settle(tester);
    await LessonRobot.continueWith(robot, 'hira-ka').playToEnd();
    // 20 XP before, then 10 + 5 + two quests.
    expect(find.text('+25'), findsOneWidget);
    expect(find.text('Achievement: Homework done'), findsOneWidget);
  });

  testWidgets('a level-up is celebrated', (tester) async {
    await prepare(tester, () => seedProgress(db)); // 65 XP; level 3 at 125.
    await tester.runAsync(() async {
      for (final id in ['hira-ta', 'hira-na', 'hira-ha', 'hira-ma']) {
        await progressAt(
          db,
          testNow,
        ).recordLessonCompletion(lessonId: id, xp: 10, accuracy: 0.5);
      }
    });
    await pumpApp(tester, db);
    final entries = await db.select(db.xpTransactions).get();
    final before = entries.fold(0, (sum, entry) => sum + entry.amount);
    expect(before, inInclusiveRange(110, 124));
    final robot = LessonRobot(tester);
    await robot.open('hira-ya');
    await robot.playToEnd();
    expect(find.text('You reached level 3!'), findsOneWidget);
  });

  testWidgets('the calendar shows stamps and earlier months', (tester) async {
    await prepare(tester, () async {
      await seedProgress(db);
      await progressAt(
        db,
        DateTime(2026, 5, 20, 12),
      ).recordLessonCompletion(lessonId: 'hira-ta', xp: 10, accuracy: 1);
    });
    await pumpApp(tester, db);
    await tester.tap(find.text('Calendar'));
    await settle(tester);
    expect(find.text('June 2026'), findsOneWidget);
    expect(find.bySemanticsLabel('17 June, today, studied'), findsOneWidget);
    expect(find.bySemanticsLabel('30 June'), findsOneWidget);
    IconButton button(String tip) => tester.widget(
      find.ancestor(of: find.byTooltip(tip), matching: find.byType(IconButton)),
    );
    expect(button('Later month').onPressed, isNull);
    await tester.tap(find.byTooltip('Earlier month'));
    await settle(tester);
    expect(find.text('May 2026'), findsOneWidget);
    expect(find.bySemanticsLabel('20 May, studied'), findsOneWidget);
    expect(button('Earlier month').onPressed, isNull);
    await tester.tap(find.byTooltip('Later month'));
    await settle(tester);
    expect(find.text('June 2026'), findsOneWidget);
    await tester.tap(find.text('Home').first);
    await settle(tester);
    expect(find.text('4-day streak'), findsOneWidget);
  });

  // Last lesson was the day before yesterday.
  Future<void> openAfterMissedDay(WidgetTester tester) =>
      pumpApp(tester, db, clock: () => testNow.add(const Duration(days: 2)));

  testWidgets('opening the app after a missed day uses a note', (tester) async {
    await prepare(tester, () => seedProgress(db));
    await openAfterMissedDay(tester);
    expect(find.text('4-day streak'), findsOneWidget);
    await tester.tap(find.text('Calendar'));
    await settle(tester);
    expect(find.bySemanticsLabel('18 June, excused'), findsOneWidget);
    expect(find.text('0 notes left'), findsOneWidget);
  });

  testWidgets('with notes switched off, a missed day ends the streak', (
    tester,
  ) async {
    await prepare(tester, () => seedProgress(db));
    await pumpApp(tester, db);
    await tester.tap(find.text('Calendar'));
    await settle(tester);
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await settle(tester);
    final saved = await db.select(db.settings).get();
    expect(
      saved.singleWhere((s) => s.key == 'streak_protection').value,
      'false',
    );
  });

  testWidgets('switched off, nothing is excused at start-up', (tester) async {
    await prepare(tester, () async {
      await seedProgress(db);
      await db
          .into(db.settings)
          .insert(
            SettingsCompanion.insert(
              key: 'streak_protection',
              value: 'false',
              updatedAt: testNow,
            ),
          );
    });
    await openAfterMissedDay(tester);
    expect(find.text('Your attendance card'), findsOneWidget);
  });

  testWidgets('a day missed while the app stays open is excused', (
    tester,
  ) async {
    await prepare(tester, () => seedProgress(db));
    var now = testNow;
    await pumpApp(tester, db, clock: () => now);
    now = testNow.add(const Duration(days: 2));
    for (final state in [
      AppLifecycleState.inactive, AppLifecycleState.hidden, //
      AppLifecycleState.inactive, AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(find.text('4-day streak'), findsOneWidget);
    expect(find.text('Study today to keep it going.'), findsOneWidget);
  });

  testWidgets('achievements show what is earned and what is next', (
    tester,
  ) async {
    await prepare(tester, () => seedProgress(db));
    await pumpApp(tester, db);
    await tester.tap(find.text('Profile'));
    await settle(tester);
    expect(find.text('2 of 14 earned'), findsOneWidget);
    await tester.tap(find.text('See all'));
    await settle(tester);
    expect(find.text('2 of 14 achievements'), findsOneWidget);
    expect(find.textContaining('Earned on'), findsNWidgets(2));
    expect(find.text('15/46'), findsOneWidget);
    expect(find.text('4/7'), findsOneWidget);
  });

  testWidgets('the leaderboard is labelled as a sample and moves with XP', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await tester.tap(find.text('Leaderboard'));
    await settle(tester);
    expect(find.textContaining('samples, not real people'), findsOneWidget);
    expect(find.text('Student (you)'), findsOneWidget);
    expect(find.text('5 days left'), findsOneWidget);
    expect(find.text('You are number 1'), findsNothing);
    for (var i = 0; i < 30; i++) {
      await progressAt(
        db,
        testNow,
      ).recordLessonCompletion(lessonId: 'hira-a', xp: 10, accuracy: 1);
    }
    await settle(tester);
    expect(find.text('You are number 1'), findsOneWidget);
    expect(find.text('You are at the top. Keep it up!'), findsOneWidget);
  });

  for (final size in const [Size(320, 640), Size(820, 1180)]) {
    testWidgets('no overflow in the new pages at $size with large text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await prepare(tester, () => seedProgress(db));
      await pumpApp(tester, db, size: size);
      final robot = LessonRobot(tester);
      for (final path in ['/home/attendance', '/profile/achievements']) {
        robot.router.go(path);
        await settle(tester);
      }
      await robot.open('hira-ta');
      await robot.playToEnd();
      expect(tester.takeException(), isNull);
      expect(find.text('Perfect lesson!'), findsOneWidget);
    });
  }
}
