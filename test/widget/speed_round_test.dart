import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/audio/domain/speech_player.dart';
import 'package:tapzlingo/features/lesson/presentation/widgets/answer_tile.dart';

import '../support/harness.dart';
import '../support/speed_robot.dart';

void main() {
  // One database for each test.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late FakeSoundEffects sounds;
  setUp(() {
    db = memoryDatabase();
    sounds = FakeSoundEffects();
  });

  Future<SpeedRobot> open(
    WidgetTester tester, {
    Size size = const Size(1440, 900),
  }) async {
    await tester.runAsync(() async {
      await seed(db);
      await seedProgress(db);
    });
    await pumpApp(
      tester,
      db,
      size: size,
      sounds: sounds,
      speech: FakeSpeech(available: true),
    );
    await tester.tap(find.text('Practice'));
    await settle(tester);
    await tester.ensureVisible(find.text('Play'));
    await tester.pump();
    await tester.tap(find.text('Play'));
    await settle(tester);
    return SpeedRobot(tester);
  }

  Future<void> start(WidgetTester tester) async {
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump();
  }

  Future<List<int>> practiceXp() async => [
    for (final row in await db.select(db.xpTransactions).get())
      if (row.source == 'practice') row.amount,
  ];

  testWidgets('a round counts, saves and can be played again', (tester) async {
    final robot = await open(tester);
    expect(find.textContaining('Your best'), findsNothing);
    await start(tester);
    for (var i = 0; i < 5; i++) {
      await robot.answer();
    }
    final missed = robot.asked;
    await robot.answer(right: false);
    expect(find.text('Time\'s up!'), findsNothing);
    await robot.runOut();

    expect(find.text('New record!'), findsOneWidget);
    expect(find.text('5 right answers'), findsOneWidget);
    expect(find.textContaining('+3 XP'), findsOneWidget);
    expect(find.text('Worth another look'), findsOneWidget);
    expect(find.text(missed), findsOneWidget);
    expect(await practiceXp(), [3]);
    expect(sounds.played, [
      ...List.filled(5, SoundEffect.correct),
      SoundEffect.wrong,
      SoundEffect.finish,
    ]);

    await tester.tap(find.text('Play again'));
    await tester.pump();
    await tester.pump();
    await robot.answer();
    await robot.runOut();
    expect(find.text('Time\'s up!'), findsOneWidget);
    expect(find.text('1 right answer'), findsOneWidget);
    expect(find.text('Worth another look'), findsNothing);
    await tester.tap(find.text('Back to practice'));
    await settle(tester);
    expect(find.text('Your best: 5 in 60 seconds'), findsOneWidget);
  });

  testWidgets('answers leave the review schedule alone', (tester) async {
    final robot = await open(tester);
    final before = await db.select(db.reviewSchedules).get();
    await start(tester);
    await robot.answer();
    await robot.answer(right: false);
    await robot.runOut();
    expect(await db.select(db.reviewSchedules).get(), before);
  });

  testWidgets('without a right answer nothing is earned', (tester) async {
    final robot = await open(tester);
    await start(tester);
    await robot.answer(right: false);
    await robot.runOut();
    expect(find.text('0 right answers'), findsOneWidget);
    expect(find.text('New record!'), findsNothing);
    expect(await practiceXp(), isEmpty);
  });

  testWidgets('a second tap does not answer the next question', (tester) async {
    final robot = await open(tester);
    await start(tester);
    final first = robot.asked;
    await robot.tap();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byType(AnswerTile).first);
    await tester.pump(const Duration(milliseconds: 250));
    expect(robot.asked, isNot(first));
    expect(robot.tiles.map((t) => t.look), everyElement(TileLook.idle));
    expect(sounds.played, [SoundEffect.correct]);
    await robot.runOut();
    expect(find.text('1 right answer'), findsOneWidget);
  });

  testWidgets('tapping on after the end does not start a round', (
    tester,
  ) async {
    await open(tester);
    await start(tester);
    await tester.pump(const Duration(seconds: 60));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Play again'));
    await tester.pump();
    expect(find.text('0 right answers'), findsOneWidget);
    await settle(tester);
    expect(find.byType(AnswerTile), findsNothing);
  });

  testWidgets('works with the keyboard', (tester) async {
    final robot = await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      final key = [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit3,
        LogicalKeyboardKey.digit4,
      ][robot.place()];
      await tester.sendKeyEvent(key);
      await tester.pump(const Duration(milliseconds: 310));
    }
    await robot.runOut();
    expect(find.text('3 right answers'), findsOneWidget);
  });

  testWidgets('the clock waits while the app is out of sight', (tester) async {
    final robot = await open(tester);
    await start(tester);
    await robot.answer();
    void go(List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);
    go([AppLifecycleState.inactive, AppLifecycleState.hidden]);
    await tester.pump(const Duration(seconds: 90));
    go([AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    expect(find.byType(AnswerTile), findsNWidgets(4));
    await robot.runOut();
    expect(find.text('1 right answer'), findsOneWidget);
  });

  testWidgets('a minute stays a minute with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester);
    await start(tester);
    await tester.pump(const Duration(milliseconds: 55500));
    expect(find.byType(AnswerTile), findsNWidgets(4));
    expect(find.text('5 s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    expect(find.text("Time's up!"), findsOneWidget);
  });

  testWidgets('leaving halfway counts for nothing', (tester) async {
    final robot = await open(tester);
    await start(tester);
    await robot.tap();
    await tester.tap(find.byTooltip('Leave'));
    await settle(tester);
    expect(find.text('Your memory'), findsOneWidget);
    await tester.pump(const Duration(seconds: 70));
    expect(await practiceXp(), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving at the very end still saves', (tester) async {
    final robot = await open(tester);
    await start(tester);
    await robot.answer();
    await tester.pump(const Duration(seconds: 60));
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(await practiceXp(), [1]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed save can be tried again', (tester) async {
    final robot = await open(tester);
    await start(tester);
    await robot.answer();
    await db.customStatement(
      'CREATE TRIGGER broken BEFORE INSERT ON xp_transactions '
      "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
    );
    await robot.runOut();
    expect(find.textContaining('could not be saved'), findsOneWidget);
    await db.customStatement('DROP TRIGGER broken');
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.textContaining('+1 XP'), findsOneWidget);
    expect(await practiceXp(), [1]);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final robot = await open(tester, size: const Size(320, 640));
    await tester.ensureVisible(find.text('Start'));
    await start(tester);
    await robot.runOut();
    expect(tester.takeException(), isNull);
  });
}
