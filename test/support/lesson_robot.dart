import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/app/router.dart';
import 'package:tapzlingo/features/lesson/application/lesson_player.dart';
import 'package:tapzlingo/features/lesson/domain/exercise.dart';
import 'package:tapzlingo/features/lesson/domain/lesson_session.dart';
import 'package:tapzlingo/features/lesson/domain/sentence_order.dart';
import 'package:tapzlingo/features/lesson/presentation/widgets/answer_tile.dart';
import 'package:tapzlingo/features/lesson/presentation/widgets/writing_view.dart';
import 'package:tapzlingo/features/practice/domain/practice_book.dart';
import 'package:tapzlingo/features/writing/domain/stroke.dart';

import 'harness.dart';

/// The tiles, in order, that the shown solution describes.
List<String> solutionTiles(TileExercise exercise) =>
    exercise.kind == ExerciseKind.arrange
    ? japaneseTiles(exercise.solution.split(' (').first)
    : englishTiles(exercise.solution);

/// Plays lessons by tapping and typing in the real interface.
class LessonRobot {
  LessonRobot(this.tester);

  /// Carries on after "Next lesson" has opened another one.
  factory LessonRobot.continueWith(LessonRobot robot, String lessonId) =>
      LessonRobot(robot.tester).._request = PlayLesson(lessonId);

  /// Joins a practice session that is already open.
  factory LessonRobot.practising(WidgetTester tester, PracticeMode mode) =>
      LessonRobot(tester).._request = PlayPractice(mode);

  final WidgetTester tester;
  late PlayRequest _request;

  ProviderContainer get _container =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

  GoRouter get router => _container.read(routerProvider);

  PlayerState get state =>
      _container.read(lessonPlayerProvider(_request)).value!;
  LessonSession get session => state.session;

  Future<void> open(String lessonId) async {
    _request = PlayLesson(lessonId);
    unawaited(router.push('/play/$lessonId'));
    await settle(tester);
  }

  Future<void> openPractice(PracticeMode mode) async {
    _request = PlayPractice(mode);
    unawaited(router.push('/review/${mode.name}'));
    await settle(tester);
  }

  /// Scrolls to a tile, then taps it. Used tiles keep their place but cannot
  /// be tapped, so they are left out once it is on screen.
  Future<void> _tapTile(String label, {bool last = false}) async {
    final tiles = find.ancestor(
      of: find.text(label),
      matching: find.byType(AnswerTile),
    );
    await tester.ensureVisible(last ? tiles.last : tiles.first);
    await tester.pump();
    final usable = tiles.hitTestable();
    await tester.tap(last ? usable.last : usable.first);
    await tester.pump();
  }

  static const _scribble = Stroke([
    (x: 30, y: 1060),
    (x: 1060, y: 1060),
    (x: 30, y: 1060),
    (x: 1060, y: 1060),
  ]);

  /// Draws on the writing pad with a real touch.
  Future<void> draw(Stroke stroke) async {
    final pad = find.byKey(WritingView.padKey);
    await tester.ensureVisible(pad);
    await tester.pump();
    final area = tester.getRect(pad);
    Offset at(InkPoint point) =>
        area.topLeft + Offset(point.x, point.y) * (area.width / Stroke.size);
    final touch = await tester.startGesture(at(stroke.points.first));
    for (final point in stroke.points.skip(1)) {
      await touch.moveTo(at(point));
    }
    await touch.up();
    await tester.pump();
  }

  Future<void> press(String button) async {
    await tester.tap(find.widgetWithText(FilledButton, button));
    await settle(tester);
  }

  /// Answers the current question and checks it.
  Future<void> answer({bool correct = true}) async {
    switch (session.current) {
      case Introduction() || Explanation() || Conversation():
        return press('Got it');
      case Flashcard():
        await press('Show answer');
        return press(correct ? 'I knew it' : 'Not yet');
      case final ChoiceExercise exercise:
        final index = correct
            ? exercise.answer
            : (exercise.answer + 1) % exercise.choices.length;
        await _tapTile(exercise.choices[index].label);
      case final WritingExercise exercise:
        if (!correct) {
          for (var i = 0; i <= exercise.allowedMisses; i++) {
            await draw(_scribble);
          }
        }
        for (final stroke in exercise.strokes) {
          await draw(stroke);
        }
        return settle(tester);
      case final MatchExercise exercise:
        if (!correct) {
          await _tapTile(exercise.pairs[0].$1);
          await _tapTile(exercise.pairs[1].$2, last: true);
          await tester.pump(const Duration(seconds: 1));
        }
        for (final (japanese, meaning) in exercise.pairs) {
          await _tapTile(japanese);
          await _tapTile(meaning, last: true);
        }
        return settle(tester);
      case final TileExercise exercise:
        final tiles = solutionTiles(exercise);
        for (final tile in correct ? tiles : tiles.reversed.take(2)) {
          await _tapTile(tile, last: true);
        }
      case final TypeExercise exercise:
        await tester.enterText(
          find.byType(TextField),
          correct ? exercise.readings.first : 'zzz',
        );
        await tester.pump();
    }
    await press('Check');
  }

  Future<void> step({bool correct = true}) async {
    final isExercise =
        session.current is Exercise && session.current is! Flashcard;
    await answer(correct: correct);
    if (isExercise) await press('Continue');
  }

  Future<void> playUntil(ExerciseKind kind) async {
    for (var i = 0; i < 40; i++) {
      final current = session.current;
      if (current is Exercise && current.kind == kind) return;
      await step();
    }
    fail('No $kind in this lesson');
  }

  Future<void> playToEnd() async {
    for (var i = 0; i < 60 && session.phase == SessionPhase.asking; i++) {
      await step();
    }
    expect(session.phase, SessionPhase.finished);
    await settle(tester);
  }
}
