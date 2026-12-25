import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/widgets/teacher.dart';
import 'package:tapzlingo/features/audio/domain/speech_player.dart';
import 'package:tapzlingo/features/gamification/data/drift_progress_repository.dart';
import 'package:tapzlingo/features/gamification/domain/lesson_reward.dart';
import 'package:tapzlingo/features/lesson/domain/exercise.dart';
import 'package:tapzlingo/features/lesson/domain/lesson_session.dart';

import 'package:tapzlingo/features/lesson/presentation/widgets/choice_view.dart';
import 'package:tapzlingo/features/lesson/presentation/widgets/teacher_reaction.dart';
import 'package:tapzlingo/features/lesson/presentation/widgets/writing_view.dart';
import 'package:tapzlingo/features/writing/domain/stroke.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';

class _FailsOnce extends DriftProgressRepository {
  _FailsOnce(AppDatabase db) : super(db, () => testNow);
  bool _failed = false;

  @override
  Future<LessonReward> recordLessonCompletion({
    required String lessonId,
    required int xp,
    required double accuracy,
    Map<String, bool> results = const {},
  }) async {
    if (!_failed) {
      _failed = true;
      throw StateError('disk full');
    }
    return super.recordLessonCompletion(
      lessonId: lessonId,
      xp: xp,
      accuracy: accuracy,
      results: results,
    );
  }
}

class _BrokenSpeech extends FakeSpeech {
  @override
  Future<SpeechCoverage> load() async => throw StateError('no speech service');
}

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  testWidgets('from home: play, earn XP, start a streak, go on', (
    tester,
  ) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playToEnd();

    expect(find.text('Perfect lesson!'), findsOneWidget);
    expect(find.text('+20'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Day streak'), findsOneWidget);
    final row = await db.select(db.lessonProgress).getSingle();
    expect((row.lessonId, row.bestAccuracy, row.completions), ('hira-a', 1, 1));

    await tester.tap(find.text('Back to home'));
    await settle(tester);
    expect(find.text('20 / 20 XP'), findsOneWidget);
    expect(find.text('1-day streak'), findsOneWidget);
    expect(find.text('Continue learning'), findsOneWidget);
  });

  testWidgets('next lesson opens the following lesson', (tester) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playToEnd();
    await tester.tap(find.text('Next lesson'));
    await settle(tester);
    expect(find.text('New character'), findsOneWidget);
    expect(
      find.text('か').evaluate().length + find.text('き').evaluate().length,
      1,
    );
  });

  for (final id in [
    'kata-wa',
    'hira-da',
    'words-animals-1',
    'words-greetings-2',
    'grammar-mashita',
    'kanji-week-1',
    'hira-pa',
    'hira-small-tsu',
    'kata-long',
    'talk-tickets',
  ]) {
    testWidgets('$id can be finished with every answer wrong once', (
      tester,
    ) async {
      await pumpApp(
        tester,
        db,
        size: const Size(390, 844),
        speech: FakeSpeech(available: true),
      );
      final robot = LessonRobot(tester);
      await robot.open(id);
      final missed = <LessonStep>{};
      for (var i = 0; i < 80; i++) {
        if (robot.session.phase != SessionPhase.asking) break;
        final step = robot.session.current;
        await robot.step(correct: step is Introduction || !missed.add(step));
      }
      await settle(tester);
      expect(find.text('Lesson finished!'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      final earned = await db.select(db.xpTransactions).getSingle();
      expect(earned.amount, 10);
    });
  }

  testWidgets('a wrong answer explains itself', (tester) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playUntil(ExerciseKind.multipleChoice);
    await robot.answer(correct: false);
    expect(find.text('Not quite'), findsOneWidget);
    expect(find.textContaining('You chose:'), findsOneWidget);
    expect(find.textContaining('is read'), findsNWidgets(2));
  });

  testWidgets('the keyboard alone can play', (tester) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    Future<void> press(LogicalKeyboardKey key, [String? character]) async {
      await tester.sendKeyEvent(key, character: character);
      await settle(tester);
    }

    for (var i = 0; i < 4; i++) {
      final step = robot.session.current;
      if (step is ChoiceExercise) {
        await press(LogicalKeyboardKey.digit1, '1');
        expect(robot.session.phase, SessionPhase.asking);
        await press(LogicalKeyboardKey.enter);
        expect(robot.session.phase, SessionPhase.feedback);
      }
      final before = robot.session.moves;
      await press(LogicalKeyboardKey.enter);
      expect(robot.session.moves, before + 1);
    }
  });

  testWidgets('typing questions take the keyboard focus', (tester) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playUntil(ExerciseKind.type);
    expect(tester.testTextInput.isVisible, isTrue);
    final step = robot.session.current as TypeExercise;
    tester.testTextInput.enterText(step.readings.first);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(find.text('Correct!'), findsWidgets);
  });

  testWidgets('after typing, enter checks and enter goes on', (tester) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playUntil(ExerciseKind.type);
    final step = robot.session.current as TypeExercise;
    tester.testTextInput.enterText(step.readings.first);
    await tester.pump();
    // As on a real keyboard: the key event, then the field's own action.
    if (!await tester.sendKeyEvent(LogicalKeyboardKey.enter)) {
      await tester.testTextInput.receiveAction(TextInputAction.done);
    }
    await settle(tester);
    expect(find.text('Correct!'), findsWidgets);
    final before = robot.session.moves;
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(robot.session.moves, before + 1);
  });

  group('a double click', () {
    /// Two clicks as fast as a hand makes them. The second is only dealt with
    /// a second later, as when the device is busy drawing.
    Future<void> doubleClick(WidgetTester tester, String button) async {
      final place = tester.getCenter(find.widgetWithText(FilledButton, button));
      for (final time in const [
        Duration(seconds: 100),
        Duration(seconds: 100, milliseconds: 150),
      ]) {
        final click = await tester.createGesture();
        await click.down(place, timeStamp: time);
        await click.up(timeStamp: time);
        await settle(tester);
      }
    }

    testWidgets('does not skip a new character', (tester) async {
      await pumpApp(tester, db);
      final robot = LessonRobot(tester);
      await robot.open('hira-a');
      await doubleClick(tester, 'Got it');
      expect(robot.session.moves, 1);
      expect(robot.session.current, isA<Introduction>());
      // The button works again right after.
      await robot.press('Got it');
      expect(robot.session.moves, 2);
    });

    testWidgets('leaves the Enter key working', (tester) async {
      await pumpApp(tester, db);
      final robot = LessonRobot(tester);
      await robot.open('hira-a');
      await doubleClick(tester, 'Got it');
      expect(robot.session.moves, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      expect(robot.session.moves, 2);
    });

    testWidgets('does not skip the verdict or what follows it', (tester) async {
      await pumpApp(tester, db);
      final robot = LessonRobot(tester);
      await robot.open('hira-a');
      await robot.playUntil(ExerciseKind.multipleChoice);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1, character: '1');
      await tester.pump();
      await doubleClick(tester, 'Check');
      expect(robot.session.phase, SessionPhase.feedback);
      await robot.press('Continue');
      await robot.answer();
      final before = robot.session.moves;
      await doubleClick(tester, 'Continue');
      expect(robot.session.moves, before + 1);
      expect(robot.session.current, isA<Introduction>());
    });
  });

  testWidgets('keys still work after the focus was lost', (tester) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    for (var i = 0; i < 2; i++) {
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      final before = robot.session.moves;
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      // Exactly one step: the key must not count twice.
      expect(robot.session.moves, before + 1);
    }
    // An open question about leaving keeps the keyboard to itself.
    await tester.tap(find.byTooltip('Leave lesson'));
    await settle(tester);
    final before = robot.session.moves;
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(robot.session.moves, before);
  });

  group('the teacher', () {
    const phone = Size(390, 844);

    // Right answers get one of many faces, but never a sad one.
    final cheerful = find.byWidgetPredicate(
      (w) =>
          w is Teacher &&
          w.mood != Mood.worried &&
          w.mood != Mood.surprised &&
          w.mood != Mood.thinking,
    );

    testWidgets('is happy or worried, and marks five in a row', (tester) async {
      await pumpApp(tester, db, size: phone);
      final robot = LessonRobot(tester);
      await robot.open('hira-ka');
      var right = 0;
      while (right < LessonSession.flowerEvery) {
        while (robot.session.current is! Exercise) {
          await robot.press('Got it');
        }
        expect(find.byType(Teacher), findsNothing);
        await robot.answer();
        right++;
        await settle(tester);
        expect(cheerful, findsOneWidget);
        final earned = right == LessonSession.flowerEvery;
        expect(
          find.text('5 in a row!'),
          earned ? findsOneWidget : findsNothing,
        );
        expect(find.text('はなまる！'), earned ? findsOneWidget : findsNothing);
        await robot.press('Continue');
      }
      while (robot.session.current is! Exercise ||
          robot.session.current is MatchExercise) {
        robot.session.current is Exercise
            ? await robot.answer()
            : await robot.press('Got it');
        if (robot.session.phase == SessionPhase.feedback) {
          await robot.press('Continue');
        }
      }
      await robot.answer(correct: false);
      await settle(tester);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Teacher &&
              const {
                Mood.worried,
                Mood.wink,
                Mood.surprised,
                Mood.thinking,
              }.contains(w.mood),
        ),
        findsOneWidget,
      );
      expect(robot.session.streak, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('is only a face on a small phone, and beside a wide question', (
      tester,
    ) async {
      await pumpApp(tester, db, size: const Size(320, 640));
      final robot = LessonRobot(tester);
      await robot.open('hira-ka');
      while (robot.session.current is! Exercise) {
        await robot.press('Got it');
      }
      await robot.answer();
      await settle(tester);
      expect(find.byType(TeacherReaction), findsNothing);
      expect(cheerful, findsOneWidget);
      expect(find.text('Correct!'), findsOneWidget);
      tester.view.physicalSize = const Size(1366, 640);
      await settle(tester);
      expect(cheerful, findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(TeacherReaction)).dx,
        greaterThan(tester.getTopRight(find.byType(ChoiceView)).dx),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('a conversation', () {
    testWidgets('plays line by line, to the end', (tester) async {
      final speech = FakeSpeech(available: true);
      await pumpApp(tester, db, speech: speech);
      final robot = LessonRobot(tester);
      await robot.open('talk-plans');
      await tester.tap(find.text('Play the conversation'));
      await settle(tester);
      expect(speech.spoken, hasLength(8));
      expect(speech.spoken.first, '土曜日は暇ですか。');
      expect(find.text('Play the conversation'), findsOneWidget);
    });

    testWidgets('plays slowly, and each line can be heard slowly', (
      tester,
    ) async {
      final speech = FakeSpeech(available: true);
      await pumpApp(tester, db, speech: speech);
      final robot = LessonRobot(tester);
      await robot.open('talk-plans');
      await tester.tap(find.text('Play slowly'));
      await settle(tester);
      expect(speech.slow, hasLength(8));
      expect(speech.slow, speech.spoken);
      await tester.tap(find.byTooltip('Listen to the sentence slowly').first);
      expect(speech.slow, hasLength(9));
      expect(speech.slow.last, '土曜日は暇ですか。');
    });

    testWidgets('stops when asked, and when left', (tester) async {
      final speech = FakeSpeech(available: true)..saying = Completer<void>();
      await pumpApp(tester, db, speech: speech);
      final robot = LessonRobot(tester);
      await robot.open('talk-plans');
      await tester.tap(find.text('Play the conversation'));
      await settle(tester);
      expect(speech.spoken, hasLength(1));
      await tester.tap(find.text('Stop'));
      speech.saying!.complete();
      await settle(tester);
      expect(speech.spoken, hasLength(1));
      expect(speech.stops, greaterThan(0));

      speech.saying = Completer<void>();
      await tester.tap(find.text('Play the conversation'));
      await settle(tester);
      await robot.press('Got it');
      speech.saying!.complete();
      await settle(tester);
      expect(speech.spoken, hasLength(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('makes way for a single line', (tester) async {
      final speech = FakeSpeech(available: true)..saying = Completer<void>();
      await pumpApp(tester, db, speech: speech);
      final robot = LessonRobot(tester);
      await robot.open('talk-plans');
      await tester.tap(find.text('Play the conversation'));
      await settle(tester);
      await tester.tap(find.byIcon(Icons.volume_up_rounded).first);
      speech.saying!.complete();
      await settle(tester);
      expect(speech.spoken, ['土曜日は暇ですか。', '土曜日は暇ですか。']);
      expect(find.text('Play the conversation'), findsOneWidget);
    });

    testWidgets('can be started again at once', (tester) async {
      final speech = FakeSpeech(available: true)..saying = Completer<void>();
      await pumpApp(tester, db, speech: speech);
      final robot = LessonRobot(tester);
      await robot.open('talk-plans');
      await tester.tap(find.text('Play the conversation'));
      await settle(tester);
      await tester.tap(find.text('Stop'));
      await settle(tester);
      await tester.tap(find.text('Play the conversation'));
      speech.saying!.complete();
      await settle(tester);
      expect(speech.spoken, hasLength(1 + 8));
    });

    testWidgets('can be read without a voice', (tester) async {
      await pumpApp(tester, db);
      final robot = LessonRobot(tester);
      await robot.open('talk-plans');
      expect(find.text('Play the conversation'), findsNothing);
      expect(find.text('Read the conversation'), findsOneWidget);
      expect(find.text('Read and listen'), findsNothing);
      expect(find.text('Yuki'), findsNWidgets(4));
      expect(find.text('You'), findsNWidgets(4));
    });
  });

  group('writing', () {
    Future<LessonRobot> open(WidgetTester tester, {Size? size}) async {
      await pumpApp(tester, db, size: size ?? const Size(390, 700));
      final robot = LessonRobot(tester);
      await robot.open('kanji-one-five');
      await robot.playUntil(ExerciseKind.write);
      return robot;
    }

    testWidgets('judges each stroke, and helps after two misses', (
      tester,
    ) async {
      final robot = await open(tester);
      final exercise = robot.session.current as WritingExercise;
      final backwards = Stroke(exercise.strokes.first.points.reversed.toList());
      await robot.draw(backwards);
      expect(find.text('Not quite. Try that stroke again.'), findsOneWidget);
      await robot.draw(backwards);
      expect(find.textContaining('Stroke 1 of'), findsOneWidget);
      for (final stroke in exercise.strokes) {
        await robot.draw(stroke);
      }
      await settle(tester);
      expect(find.textContaining('2 slips along the way'), findsOneWidget);
    });

    testWidgets('too many slips never read as praise or as pairs', (
      tester,
    ) async {
      final robot = await open(tester);
      await robot.answer(correct: false);
      expect(find.text('Keep practicing'), findsOneWidget);
      expect(find.text('All strokes done'), findsOneWidget);
      expect(find.text('Well written!'), findsNothing);
      expect(find.text('All matched'), findsNothing);
    });

    testWidgets('a stray tap is not a mistake', (tester) async {
      final robot = await open(tester);
      final exercise = robot.session.current as WritingExercise;
      for (var i = 0; i < 3; i++) {
        await robot.draw(
          const Stroke([(x: 1000, y: 1000), (x: 1010, y: 1005)]),
        );
      }
      expect(find.textContaining('Stroke 1 of'), findsOneWidget);
      expect(find.text('Not quite. Try that stroke again.'), findsNothing);
      for (final stroke in exercise.strokes) {
        await robot.draw(stroke);
      }
      await settle(tester);
      expect(find.text('Well written!'), findsOneWidget);
      expect(find.text('Correct!'), findsOneWidget);
      expect(find.textContaining('along the way'), findsNothing);
    });

    testWidgets('drawing does not scroll the page', (tester) async {
      await open(tester, size: const Size(390, 480));
      final pad = find.byKey(WritingView.padKey);
      final before = tester.getTopLeft(pad);
      await tester.drag(pad, const Offset(0, -120), warnIfMissed: false);
      await tester.pump();
      expect(tester.getTopLeft(pad), before);
    });

    testWidgets('can be skipped for the rest of the lesson', (tester) async {
      final robot = await open(tester);
      await tester.ensureVisible(find.text("I can't write now"));
      await tester.tap(find.text("I can't write now"));
      await settle(tester);
      expect(robot.session.queue.whereType<WritingExercise>(), isEmpty);
      await robot.playToEnd();
      expect(find.text('Perfect lesson!'), findsOneWidget);
    });
  });

  testWidgets('listening plays the sound and can be skipped', (tester) async {
    final speech = FakeSpeech(available: true);
    await pumpApp(tester, db, speech: speech);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playUntil(ExerciseKind.listen);
    final step = robot.session.current as ChoiceExercise;
    // Whatever was tapped on the way here was said too.
    expect(speech.spoken.last, step.speech);
    speech.spoken.clear();
    await tester.tap(find.byTooltip('Play again'));
    expect(speech.spoken, [step.speech]);
    await tester.tap(find.text("I can't listen now"));
    await settle(tester);
    if (robot.session.phase == SessionPhase.asking) await robot.playToEnd();
    expect(find.text('Perfect lesson!'), findsOneWidget);
  });

  testWidgets('broken speech does not stop a lesson', (tester) async {
    await pumpApp(tester, db, speech: _BrokenSpeech());
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playToEnd();
    expect(find.text('Perfect lesson!'), findsOneWidget);
  });

  testWidgets('hearts are off until chosen, then run out kindly', (
    tester,
  ) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    expect(robot.session.hearts, isNull);
    await tester.tap(find.byTooltip('Leave lesson'));
    await settle(tester);

    robot.router.go('/profile/settings');
    await settle(tester);
    await tester.ensureVisible(find.text('Play with hearts'));
    await tester.tap(find.text('Play with hearts'));
    await settle(tester);

    await robot.open('hira-a');
    expect(robot.session.hearts, 5);
    while (robot.session.phase == SessionPhase.asking) {
      await robot.step(correct: robot.session.current is Introduction);
    }
    expect(find.text('Out of hearts'), findsOneWidget);
    await tester.tap(find.text('Keep going'));
    await settle(tester);
    await robot.playToEnd();
    expect(find.text('Lesson finished!'), findsOneWidget);
  });

  testWidgets('leaving part-way asks first and saves nothing', (tester) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.step();
    await tester.tap(find.byTooltip('Leave lesson'));
    await settle(tester);
    await tester.tap(find.text('Keep learning'));
    await settle(tester);
    expect(robot.session.done, 1);
    await tester.tap(find.byTooltip('Leave lesson'));
    await settle(tester);
    await tester.tap(find.text('Leave'));
    await settle(tester);
    expect(find.text('Start learning'), findsOneWidget);
    expect(await db.select(db.xpTransactions).get(), isEmpty);
  });

  testWidgets('going back in the browser asks first too', (tester) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    // What the browser sends when its Back button is pressed.
    Future<void> goBack() async {
      await robot.router.routeInformationProvider.didPushRouteInformation(
        RouteInformation(uri: Uri.parse('/learn')),
      );
      await settle(tester);
    }

    await robot.open('hira-a');
    await robot.step();
    await goBack();
    expect(find.text('Leave this lesson?'), findsOneWidget);
    await tester.tap(find.text('Keep learning'));
    await settle(tester);
    expect(robot.session.done, 1);
    // The lesson goes on, and asks again the next time.
    await robot.step();
    expect(robot.session.done, 2);
    await goBack();
    await tester.tap(find.text('Leave'));
    await settle(tester);
    expect(find.byTooltip('Leave lesson'), findsNothing);
    expect(robot.router.state.uri.path, '/learn');

    // Nothing is lost at the very start, so there is nothing to ask.
    await robot.open('hira-a');
    await goBack();
    expect(find.text('Leave this lesson?'), findsNothing);
    expect(find.byTooltip('Leave lesson'), findsNothing);
  });

  testWidgets('introduces a word whose example is all kana', (tester) async {
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('words-objects-1');
    const example = 'スマホはどこですか。';
    for (var i = 0; i < 20; i++) {
      final step = robot.session.current;
      if (step is Introduction && step.exampleJapanese == example) break;
      await robot.step();
    }
    expect(find.text(example), findsOneWidget);
    expect(find.text('スマホ は どこ です か。'), findsNothing);
  });

  testWidgets('says how many hearts are left', (tester) async {
    await pumpApp(tester, db);
    await tester.runAsync(
      () => db
          .into(db.settings)
          .insert(
            SettingsCompanion.insert(
              key: 'hearts',
              value: 'true',
              updatedAt: testNow,
            ),
          ),
    );
    await settle(tester);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    expect(find.bySemanticsLabel('5 hearts left'), findsOneWidget);
    while (robot.session.hearts! > 1) {
      await robot.step(correct: robot.session.current is Introduction);
    }
    expect(find.bySemanticsLabel('1 heart left'), findsOneWidget);
  });

  testWidgets('a failed save can be tried again, and counts once', (
    tester,
  ) async {
    await pumpApp(
      tester,
      db,
      overrides: [progressRepositoryProvider.overrideWithValue(_FailsOnce(db))],
    );
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playToEnd();
    expect(find.textContaining('could not be saved'), findsOneWidget);
    await robot.press('Try again');
    expect(find.text('+20'), findsOneWidget);
    // Lesson, perfect bonus and one quest.
    expect(await db.select(db.xpTransactions).get(), hasLength(3));
    final row = await db.select(db.lessonProgress).getSingle();
    expect(row.completions, 1);
  });

  testWidgets('repeating a finished lesson skips the introductions', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await seed(db);
      await seedProgress(db);
    });
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    expect(robot.session.queue.whereType<Introduction>(), isEmpty);
  });

  testWidgets('an unknown lesson link leads back to the lessons', (
    tester,
  ) async {
    await pumpApp(tester, db);
    LessonRobot(tester).router.go('/play/nothing');
    await settle(tester);
    expect(find.text('See all lessons'), findsOneWidget);
  });

  for (final size in const [Size(320, 640), Size(820, 1180)]) {
    testWidgets('no overflow while playing at $size with large text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        db,
        size: size,
        speech: FakeSpeech(available: true),
      );
      final robot = LessonRobot(tester);
      await robot.open('hira-kya');
      await robot.playToEnd();
      expect(tester.takeException(), isNull);
      await robot.open('talk-understand');
      await robot.playToEnd();
      expect(tester.takeException(), isNull);
      await robot.open('kanji-language');
      await robot.playToEnd();
      expect(tester.takeException(), isNull);
      await robot.open('grammar-ja-arimasen');
      await robot.playToEnd();
      expect(tester.takeException(), isNull);
      await robot.open('words-food-2');
      var wrong = 0;
      while (robot.session.phase == SessionPhase.asking) {
        final question = robot.session.current is Exercise;
        await robot.step(correct: !question || wrong++ > 8);
      }
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Lesson finished!'), findsOneWidget);
    });
  }
}
