import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/home/presentation/widgets/lesson_cards.dart';
import 'package:tapzlingo/features/lesson/domain/exercise.dart';
import 'package:tapzlingo/features/lesson/domain/sentence_order.dart';
import 'package:tapzlingo/features/lesson/presentation/widgets/answer_tile.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';

void main() {
  late AppDatabase db;
  late FakeSpeech speech;
  setUp(() {
    db = memoryDatabase();
    speech = FakeSpeech(available: true);
  });

  Future<LessonRobot> openPage(WidgetTester tester, [String? path]) async {
    await pumpApp(tester, db, speech: speech);
    final robot = LessonRobot(tester);
    if (path != null) robot.router.go(path);
    await settle(tester);
    return robot;
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final found = find.text(text).first;
    await tester.ensureVisible(found);
    await tester.pump();
    await tester.tap(found);
    await tester.pump();
  }

  testWidgets('characters are said when tapped', (tester) async {
    final semantics = tester.ensureSemantics();
    await openPage(tester, '/learn/lesson/hira-a');
    await tapText(tester, 'い');
    expect(speech.spoken, ['い']);
    expect(
      tester.getSemantics(find.bySemanticsLabel('い, i')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('words and their sentences are said when tapped', (tester) async {
    await openPage(tester, '/learn/words');
    await tester.enterText(find.byType(TextField), 'water');
    await settle(tester);
    await tapText(tester, '水');
    expect(speech.spoken, ['みず']);
  });

  testWidgets('recently learned tiles are said when tapped', (tester) async {
    await tester.runAsync(() async {
      await seed(db);
      await seedProgress(db);
    });
    await openPage(tester);
    final tile = find.descendant(
      of: find.byType(RecentCard),
      matching: find.text('さ'),
    );
    await tester.ensureVisible(tile);
    await tester.pump();
    await tester.tap(tile);
    expect(speech.spoken, ['さ']);
  });

  testWidgets('without a voice nothing can be tapped', (tester) async {
    speech = FakeSpeech();
    await openPage(tester, '/learn/lesson/hira-a');
    await tapText(tester, 'い');
    expect(speech.spoken, isEmpty);
  });

  testWidgets('a new character is said when tapped, a question is not', (
    tester,
  ) async {
    final robot = await openPage(tester);
    await robot.open('hira-a');
    final met = robot.session.current as Introduction;
    await tapText(tester, met.japanese);
    expect(speech.spoken, [met.speech]);

    await robot.playUntil(ExerciseKind.multipleChoice);
    speech.spoken.clear();
    final question = robot.session.current as ChoiceExercise;
    await tapText(tester, question.prompt!);
    await tapText(tester, question.choices.first.label);
    expect(speech.spoken, isEmpty);
  });

  testWidgets('matching sounds says each character once it is matched', (
    tester,
  ) async {
    final robot = await openPage(tester);
    await robot.open('hira-a');
    await robot.playUntil(ExerciseKind.match);
    speech.spoken.clear();
    final (character, romaji) =
        (robot.session.current as MatchExercise).pairs.first;
    await tapText(tester, character);
    expect(speech.spoken, isEmpty);
    await tapText(tester, romaji);
    expect(speech.spoken, [character]);
  });

  testWidgets('words are said while matching them', (tester) async {
    final robot = await openPage(tester);
    await robot.open('words-greetings-1');
    await robot.playUntil(ExerciseKind.match);
    speech.spoken.clear();
    final match = robot.session.current as MatchExercise;
    await tapText(tester, match.pairs.first.$1);
    expect(speech.spoken, [match.speech.first]);
  });

  testWidgets('tiles are said when placed, not when taken back', (
    tester,
  ) async {
    final robot = await openPage(tester);
    await robot.open('grammar-desu');
    await robot.playUntil(ExerciseKind.arrange);
    speech.spoken.clear();
    final tile = (robot.session.current as TileExercise).tiles.first;
    final tiles = find.widgetWithText(AnswerTile, tile);
    await tester.tap(tiles.last, kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(speech.spoken, [saidAlone(tile)]);
    await tester.tap(tiles.first);
    await tester.pump();
    expect(speech.spoken, hasLength(1));
  });
}
