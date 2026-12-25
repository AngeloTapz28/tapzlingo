import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/learn/presentation/widgets/word_card.dart';

import '../support/harness.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  Future<void> open(WidgetTester tester, List<String> path) async {
    for (final label in path) {
      await tester.tap(find.text(label).last);
      await settle(tester);
    }
  }

  testWidgets('each stage shows its own units', (tester) async {
    await pumpApp(tester, db);
    await open(tester, ['Learn']);
    expect(find.text('Unit 1: First day of class'), findsOneWidget);
    await open(tester, ['Katakana']);
    expect(find.text('Unit 7: New semester'), findsOneWidget);
    expect(find.text('Unit 1: First day of class'), findsNothing);
    await open(tester, ['Words']);
    expect(find.text('Unit 13: Greetings'), findsOneWidget);
    expect(find.text('0 of 25 lessons finished'), findsOneWidget);
  });

  testWidgets('a word lesson lists its words', (tester) async {
    await pumpApp(tester, db, size: const Size(1440, 3000));
    await open(tester, ['Learn', 'Words']);
    await tester.tap(
      find.bySemanticsLabel(RegExp('Hello and goodbye, not started')),
    );
    await settle(tester);
    expect(find.byType(WordCard), findsNWidgets(5));
    expect(find.text('Good morning'), findsOneWidget);
  });

  testWidgets('chart says the chosen character and offers its lesson', (
    tester,
  ) async {
    final speech = FakeSpeech(available: true);
    await pumpApp(tester, db, speech: speech);
    await open(tester, ['Learn', 'Character chart']);
    expect(find.text('Open lesson'), findsNothing);
    final cell = find.bySemanticsLabel('ぬ, nu');
    await tester.tap(cell);
    await settle(tester);
    expect(speech.spoken, ['ぬ']);
    expect(tester.getSemantics(cell), isSemantics(isSelected: true));
    await tester.tap(cell);
    await tester.tap(find.byTooltip(RegExp('Listen')));
    expect(speech.spoken, ['ぬ', 'ぬ', 'ぬ']);
    expect(find.text('Start lesson'), findsNothing);
    await open(tester, ['Open lesson']);
    expect(find.text('The N row'), findsOneWidget);
    expect(find.text('Start lesson'), findsOneWidget);
  });

  testWidgets('words can be heard slowly, single sounds need not', (
    tester,
  ) async {
    final speech = FakeSpeech(available: true);
    await pumpApp(tester, db, speech: speech);
    await open(tester, ['Learn', 'Character chart']);
    for (final label in ['あ, a', 'きゃ, kya']) {
      final cell = find.bySemanticsLabel(label);
      await tester.ensureVisible(cell);
      await tester.tap(cell);
      await settle(tester);
      expect(find.byTooltip(RegExp('Listen')), findsOneWidget);
      expect(find.byTooltip(RegExp('slowly')), findsNothing);
    }
    final mark = find.bySemanticsLabel('っ, A silent beat');
    await tester.ensureVisible(mark);
    await tester.tap(mark);
    await settle(tester);
    expect(speech.slow, isEmpty);
    await tester.tap(find.byTooltip('Listen slowly'));
    expect(speech.slow, ['きって']);
  });

  testWidgets('without a voice the chart still leads to lessons', (
    tester,
  ) async {
    final speech = FakeSpeech();
    await pumpApp(tester, db, speech: speech);
    await open(tester, ['Learn', 'Character chart']);
    expect(find.textContaining('hear it'), findsNothing);
    await tester.tap(find.bySemanticsLabel('ぬ, nu'));
    await settle(tester);
    expect(find.byTooltip(RegExp('Listen')), findsNothing);
    await open(tester, ['Open lesson']);
    expect(find.text('Start lesson'), findsOneWidget);
    expect(speech.spoken, isEmpty);
  });

  testWidgets('the chosen character fits a small phone with large text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(
      tester,
      db,
      size: const Size(320, 640),
      speech: FakeSpeech(available: true),
    );
    tester.element(find.byType(Scaffold).first).go('/learn/chart');
    await settle(tester);
    for (final label in ['あ, a', 'っ, A silent beat']) {
      final cell = find.bySemanticsLabel(label);
      await tester.ensureVisible(cell);
      await tester.tap(cell);
      await settle(tester);
      expect(find.text('Open lesson').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    // The other script starts with nothing chosen.
    await tester.ensureVisible(find.text('Katakana'));
    await tester.tap(find.text('Katakana'));
    await settle(tester);
    expect(find.text('Open lesson'), findsNothing);
  });

  testWidgets('chart and lesson page show the small っ', (tester) async {
    final speech = FakeSpeech(available: true);
    await pumpApp(tester, db, speech: speech);
    await open(tester, ['Learn', 'Character chart']);
    final mark = find.bySemanticsLabel('っ, A silent beat');
    await tester.ensureVisible(mark);
    await tester.tap(mark);
    await settle(tester);
    // A silent mark is heard in a word.
    expect(find.text('As in きって'), findsOneWidget);
    expect(speech.spoken, ['きって']);
    await open(tester, ['Open lesson']);
    expect(find.text('The small っ'), findsOneWidget);
    expect(find.text('small っ'), findsOneWidget);
    expect(find.text('kitte'), findsOneWidget);
  });

  testWidgets('word list searches every field and clears', (tester) async {
    await pumpApp(tester, db);
    await open(tester, ['Learn', 'Words', 'Word list']);
    expect(find.text('128 words'), findsOneWidget);
    for (final query in ['猫', 'ねこ', 'NEKO', ' cat ']) {
      await tester.enterText(find.byType(TextField), query);
      await settle(tester);
      expect(find.text('Cat'), findsOneWidget, reason: query);
    }
    await tester.enterText(find.byType(TextField), 'zzz');
    await settle(tester);
    expect(find.textContaining('No words match "zzz"'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await settle(tester);
    expect(find.text('128 words'), findsOneWidget);
  });

  testWidgets('learned words reach the home screen and quests', (tester) async {
    await pumpApp(tester, db, size: const Size(1440, 1400));
    await progressAt(
      db,
      testNow,
    ).recordLessonCompletion(lessonId: 'words-animals-1', xp: 10, accuracy: 1);
    await settle(tester);
    expect(find.text('犬'), findsOneWidget);
    expect(find.text('Dog'), findsOneWidget);
    expect(find.text('1/1'), findsOneWidget);
  });

  for (final size in const [
    Size(320, 640), Size(390, 844), Size(820, 1180), Size(1024, 700), //
  ]) {
    testWidgets('new pages fit $size with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, db, size: size);
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await settle(tester);
        await tester.tap(finder);
        await settle(tester);
      }

      final learn = find.byIcon(Icons.menu_book_outlined).first;
      await tap(learn);
      await tap(find.byIcon(Icons.grid_view_rounded));
      expect(find.text('Character chart'), findsOneWidget);
      await tap(find.byIcon(Icons.arrow_back_rounded));
      await tap(find.text('Words'));
      await tap(find.byIcon(Icons.search_rounded));
      expect(find.text('Word list'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -6000));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
