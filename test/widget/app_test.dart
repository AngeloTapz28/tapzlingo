import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/layout/sidebar.dart';

import '../support/harness.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  const phone = Size(390, 844);
  const tablet = Size(820, 1180);

  testWidgets('a new learner starts at zero', (tester) async {
    await pumpApp(tester, db);
    expect(find.text('Start learning'), findsOneWidget);
    expect(find.text('0 / 20 XP'), findsOneWidget);
    expect(find.text('Your attendance card'), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);
  });

  testWidgets('dashboard updates live when a lesson is recorded', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await progressAt(
      db,
      testNow,
    ).recordLessonCompletion(lessonId: 'hira-a', xp: 10, accuracy: 1);
    await settle(tester);
    // The lesson, the bonus for no mistakes, and one quest.
    expect(find.text('20 / 20 XP'), findsOneWidget);
    expect(find.text('1-day streak'), findsOneWidget);
    expect(find.text('Continue learning'), findsOneWidget);
  });

  testWidgets('every section opens from the bottom bar', (tester) async {
    await pumpApp(tester, db, size: phone);
    expect(find.byType(Sidebar), findsNothing);
    for (final (label, content) in [
      ('Learn', 'Unit 1: First day of class'),
      ('Practice', 'Finish a lesson first'),
      ('Leaderboard', 'This week\'s ranking'),
      ('Profile', 'Edit profile'),
      ('Home', 'Start learning'),
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
      await settle(tester);
      expect(find.text(content), findsOneWidget, reason: label);
    }
  });

  testWidgets('keyboard shortcuts change section on desktop', (tester) async {
    await pumpApp(tester, db);
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settle(tester);
    }

    await press(LogicalKeyboardKey.digit5);
    expect(find.text('Edit profile'), findsOneWidget);
    await press(LogicalKeyboardKey.digit2);
    expect(find.text('Unit 1: First day of class'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('sidebar collapses, and stays collapsed in saved settings', (
    tester,
  ) async {
    await pumpApp(tester, db);
    expect(tester.getSize(find.byType(Sidebar)).width, 236);
    await tester.tap(find.text('Collapse menu'));
    await settle(tester);
    expect(tester.getSize(find.byType(Sidebar)).width, 84);
    final saved = await db.select(db.settings).get();
    expect(
      saved.singleWhere((s) => s.key == 'sidebar_collapsed').value,
      'true',
    );
  });

  testWidgets('tablet uses the slim sidebar', (tester) async {
    await pumpApp(tester, db, size: tablet);
    expect(tester.getSize(find.byType(Sidebar)).width, 84);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a lesson preview starts the lesson', (tester) async {
    await pumpApp(tester, db);
    await tester.tap(find.text('The K row').last);
    await settle(tester);
    expect(find.bySemanticsLabel('か, ka'), findsOneWidget);
    await tester.tap(find.text('Start lesson'));
    await settle(tester);
    expect(find.text('New character'), findsOneWidget);
    // Nothing done yet, so leaving needs no confirmation.
    await tester.tap(find.byTooltip('Leave lesson'));
    await settle(tester);
    expect(find.text('Start lesson'), findsOneWidget);
  });

  testWidgets('daily goal can be changed', (tester) async {
    await pumpApp(tester, db);
    await tester.tap(find.text('Change'));
    await settle(tester);
    await tester.tap(find.text('Honor roll'));
    await settle(tester);
    expect(find.text('0 / 50 XP'), findsOneWidget);
  });

  testWidgets('name and theme can be changed', (tester) async {
    await pumpApp(tester, db);
    await tester.tap(find.text('Profile'));
    await settle(tester);

    await tester.tap(find.text('Edit profile'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Enter a name'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Aki');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Aki'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await settle(tester);
    await tester.tap(find.text('Dark'));
    await settle(tester);
    expect(
      Theme.of(tester.element(find.text('Dark'))).brightness,
      Brightness.dark,
    );
  });

  // Any overflow throws, so building each layout is the check.
  for (final size in const [
    Size(320, 640), phone, Size(599, 900), Size(600, 900), //
    tablet, Size(1023, 700), Size(1024, 700), Size(1920, 1080),
  ]) {
    testWidgets('no overflow at $size with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.runAsync(() async {
        await seed(db);
        await seedProgress(db);
      });
      await pumpApp(tester, db, size: size);
      for (final icon in [
        Icons.menu_book_outlined,
        Icons.style_outlined,
        Icons.emoji_events_outlined,
        Icons.person_outline_rounded,
      ]) {
        await tester.tap(find.byIcon(icon).first);
        await settle(tester);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('controls are labelled and large enough', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, db, size: phone);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });
}
