import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/audio/domain/speech_player.dart';
import 'package:tapzlingo/features/lesson/domain/exercise.dart';
import 'package:tapzlingo/features/practice/domain/practice_book.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  Future<void> prepare(WidgetTester tester) => tester.runAsync(() async {
    await seed(db);
    await seedProgress(db);
  });

  Future<void> openSettings(WidgetTester tester) async {
    LessonRobot(tester).router.go('/profile/settings');
    await settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pump();
    await tester.tap(find.text(text));
    await settle(tester);
  }

  SwitchListTile tile(WidgetTester tester, String title) =>
      tester.widget(find.widgetWithText(SwitchListTile, title));

  Future<String?> saved(String key) async {
    final rows = await db.select(db.settings).get();
    return rows.where((row) => row.key == key).firstOrNull?.value;
  }

  testWidgets('every switch saves and shows its new state', (tester) async {
    await pumpApp(tester, db, speech: FakeSpeech(available: true));
    await openSettings(tester);
    for (final (title, key, before) in [
      ('Sound effects', 'sound_effects', true),
      ('Japanese voice', 'voice', true),
      ('Show romaji with words', 'romaji', true),
      ('Play with hearts', 'hearts', false),
      ('Use absence notes', 'streak_protection', true),
      ('Remind me to study', 'reminders', false),
    ]) {
      expect(tile(tester, title).value, before, reason: title);
      await tapText(tester, title);
      expect(tile(tester, title).value, !before, reason: title);
      expect(await saved(key), '${!before}', reason: title);
      await tapText(tester, title);
      expect(tile(tester, title).value, before, reason: title);
    }
  });

  testWidgets('answers and finished lessons make sounds, if wanted', (
    tester,
  ) async {
    final sounds = FakeSoundEffects();
    await pumpApp(tester, db, sounds: sounds);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playUntil(ExerciseKind.multipleChoice);
    await robot.step(correct: false);
    await robot.playToEnd();
    expect(sounds.played.first, SoundEffect.wrong);
    expect(sounds.played, contains(SoundEffect.correct));
    expect(sounds.played.last, SoundEffect.finish);
    expect(
      sounds.played.where((effect) => effect == SoundEffect.finish),
      hasLength(1),
    );

    sounds.played.clear();
    await openSettings(tester);
    await tapText(tester, 'Sound effects');
    await robot.open('hira-ka');
    await robot.playToEnd();
    expect(sounds.played, isEmpty);
  });

  testWidgets('with the voice off, nothing is spoken or listened for', (
    tester,
  ) async {
    await prepare(tester);
    final speech = FakeSpeech(available: true);
    await pumpApp(tester, db, speech: speech);
    await openSettings(tester);
    await tester.tap(find.byTooltip(RegExp('Hear a sample')));
    expect(speech.spoken, ['こんにちは']);
    await tapText(tester, 'Japanese voice');
    expect(find.byTooltip(RegExp('Hear a sample')), findsNothing);
    final robot = LessonRobot(tester);
    await robot.open('hira-ta');
    expect(find.byIcon(Icons.volume_up_rounded), findsNothing);
    expect(
      robot.session.queue.whereType<Exercise<Object?>>().map((e) => e.kind),
      isNot(contains(ExerciseKind.listen)),
    );
    robot.router.go('/practice');
    await settle(tester);
    expect(find.text('Needs a Japanese voice. See Settings'), findsOneWidget);
  });

  testWidgets('listening can be repeated slowly', (tester) async {
    await prepare(tester);
    final speech = FakeSpeech(available: true);
    await pumpApp(tester, db, speech: speech);
    final robot = LessonRobot(tester);
    await robot.openPractice(PracticeMode.listening);
    expect(find.text('Your device\'s computer voice'), findsOneWidget);
    await tester.tap(find.text('Play slowly'));
    expect((speech.spoken.length, speech.slow.length), (2, 1));
  });

  testWidgets('the answer can be heard after checking', (tester) async {
    final speech = FakeSpeech(available: true);
    await pumpApp(tester, db, speech: speech);
    final robot = LessonRobot(tester);
    await robot.open('words-animals-1');
    await robot.playUntil(ExerciseKind.multipleChoice);
    final question = robot.session.current as ChoiceExercise;
    await robot.answer();
    await tester.tap(find.byIcon(Icons.volume_up_rounded));
    expect(speech.spoken.last, question.spoken);
  });

  testWidgets('a device without a voice says how to get one', (tester) async {
    await pumpApp(tester, db);
    await openSettings(tester);
    expect(tile(tester, 'Japanese voice').onChanged, isNull);
    expect(find.textContaining('has no Japanese voice'), findsOneWidget);
  });

  testWidgets('romaji can be hidden from words, not from characters', (
    tester,
  ) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('words-animals-1');
    expect(find.textContaining('inu'), findsOneWidget);
    await openSettings(tester);
    await tapText(tester, 'Show romaji with words');
    await robot.open('words-animals-1');
    expect(find.textContaining('いぬ'), findsWidgets);
    expect(find.textContaining('inu'), findsNothing);
    await robot.open('hira-a');
    expect(find.text('a'), findsOneWidget);
  });

  group('reminders', () {
    final tonight = DateTime(2026, 6, 17, 19);
    final tomorrow = DateTime(2026, 6, 18, 19);

    testWidgets('switch on, follow the day, and switch off', (tester) async {
      final reminders = FakeReminders();
      await pumpApp(tester, db, reminders: reminders);
      expect(reminders.times, isEmpty);
      await openSettings(tester);
      await tapText(tester, 'Remind me to study');
      expect(reminders.times, hasLength(7));
      expect(reminders.times.first, tonight);
      expect(find.text('7:00 PM'), findsOneWidget);

      // Studying today makes tonight's reminder unnecessary.
      final robot = LessonRobot(tester);
      await robot.open('hira-a');
      await robot.playToEnd();
      expect(reminders.times.first, tomorrow);

      await openSettings(tester);
      await tapText(tester, 'Remind me to study');
      expect(reminders.times, isEmpty);
    });

    testWidgets('the time can be changed', (tester) async {
      final reminders = FakeReminders();
      await pumpApp(tester, db, reminders: reminders);
      await openSettings(tester);
      await tapText(tester, 'Remind me to study');
      await tapText(tester, 'Time');
      await tester.tap(find.text('AM'));
      await settle(tester);
      await tester.tap(find.text('OK'));
      await settle(tester);
      expect(find.text('7:00 AM'), findsOneWidget);
      // Seven has passed today: it is nine in the morning.
      expect(reminders.times.first, DateTime(2026, 6, 18, 7));
      expect(await saved('reminder_minute'), '420');
    });

    testWidgets('stay off when notifications are refused', (tester) async {
      final reminders = FakeReminders(allow: false);
      await pumpApp(tester, db, reminders: reminders);
      await openSettings(tester);
      await tapText(tester, 'Remind me to study');
      expect(tile(tester, 'Remind me to study').value, isFalse);
      expect(find.textContaining('Notifications are blocked'), findsOneWidget);
      expect(reminders.times, isEmpty);
    });

    testWidgets('are closed where they cannot work', (tester) async {
      await pumpApp(tester, db, reminders: FakeReminders(isSupported: false));
      await openSettings(tester);
      expect(tile(tester, 'Remind me to study').onChanged, isNull);
      expect(
        find.text('Not available on this kind of device.'),
        findsOneWidget,
      );
    });

    testWidgets('a scheduling failure is shown', (tester) async {
      final reminders = FakeReminders()..failing = true;
      await pumpApp(tester, db, reminders: reminders);
      await openSettings(tester);
      await tapText(tester, 'Remind me to study');
      expect(find.textContaining('could not be scheduled'), findsOneWidget);
      reminders.failing = false;
      await tapText(tester, 'Try again');
      expect(find.textContaining('could not be scheduled'), findsNothing);
      expect(reminders.times, hasLength(7));
    });
  });

  testWidgets('a new picture shows on the profile and leaderboard', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await tester.tap(find.text('Profile'));
    await settle(tester);
    await tester.tap(find.text('Edit profile'));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Rocket'));
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.byIcon(Icons.rocket_launch_rounded), findsOneWidget);
    await tester.tap(find.text('Leaderboard'));
    await settle(tester);
    expect(find.byIcon(Icons.rocket_launch_rounded), findsOneWidget);
  });

  testWidgets('the profile shows real totals and weekly activity', (
    tester,
  ) async {
    await prepare(tester);
    await tester.runAsync(() async {
      await progressAt(
        db,
        testNow,
      ).recordPractice(xp: 5, results: const {'kana:あ': true});
    });
    await pumpApp(tester, db);
    await tester.tap(find.text('Profile'));
    await settle(tester);
    for (final (label, value) in [
      ('Total XP', '70'),
      ('Characters learned', '15'),
      ('Practice sessions', '1'),
      // Best scores of 100, 90 and 100.
      ('Average best score', '97%'),
    ]) {
      expect(
        find.bySemanticsLabel(RegExp('^$value\n$label')),
        findsOneWidget,
        reason: label,
      );
    }
    // Monday 10, Tuesday 15, Wednesday 25. Sunday was last week.
    expect(find.text('50 XP in total'), findsOneWidget);
    expect(find.text('Wednesday: 25 XP'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Tuesday, 15 XP'));
    await settle(tester);
    expect(find.text('Tuesday: 15 XP'), findsOneWidget);
    await tester.tap(find.byTooltip('Earlier week'));
    await settle(tester);
    expect(find.text('Last week'), findsOneWidget);
    expect(find.text('Sunday: 20 XP'), findsOneWidget);
    final earlier = find.ancestor(
      of: find.byTooltip('Earlier week'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(earlier).onPressed, isNull);
  });

  testWidgets('a new learner sees an empty chart, not an error', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await tester.tap(find.text('Profile'));
    await settle(tester);
    expect(find.text('0 XP in total'), findsOneWidget);
    expect(find.text('–'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('licenses open', (tester) async {
    await pumpApp(tester, db);
    await openSettings(tester);
    await tapText(tester, 'Licenses');
    expect(find.text('Tapzlingo'), findsWidgets);
    expect(find.byType(LicensePage), findsOneWidget);
  });

  for (final size in const [Size(320, 640), Size(820, 1180)]) {
    testWidgets('no overflow at $size with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await prepare(tester);
      await pumpApp(
        tester,
        db,
        size: size,
        speech: FakeSpeech(available: true),
      );
      await openSettings(tester);
      await tapText(tester, 'Remind me to study');
      final robot = LessonRobot(tester);
      robot.router.go('/profile');
      await settle(tester);
      await tapText(tester, 'Edit profile');
      await tapText(tester, 'Cancel');
      robot.router.go('/learn/words');
      await settle(tester);
      await robot.openPractice(PracticeMode.listening);
      await robot.playToEnd();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('profile and settings controls are labelled and large enough', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, db, size: const Size(390, 844));
    for (final path in ['/profile', '/profile/settings']) {
      LessonRobot(tester).router.go(path);
      await settle(tester);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    }
    handle.dispose();
  });
}
