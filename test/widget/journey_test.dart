import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/widgets/teacher.dart';
import 'package:tapzlingo/features/learn/presentation/places/lesson_disc.dart';
import 'package:tapzlingo/features/learn/presentation/places/place_painter.dart';

import '../support/harness.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    await tester.runAsync(() async {
      await seed(db);
      await seedProgress(db);
    });
    await pumpApp(tester, db, size: size);
    await tester.tap(find.text('Learn').last);
    await settle(tester);
  }

  /// What moves in each unit, from the first to the last.
  List<Animation<double>> times(WidgetTester tester) => [
    for (final paint in tester.widgetList<CustomPaint>(
      find.byType(CustomPaint),
    ))
      if (paint.painter case PlaceMotionPainter(:final time)) time,
  ];

  testWidgets('the button and the name both open a lesson', (tester) async {
    await open(tester);
    final disc = find.bySemanticsLabel(RegExp('The K row, completed'));
    await tester.ensureVisible(disc);
    await tester.pump();
    await tester.tap(disc);
    await settle(tester);
    expect(find.text('All lessons'), findsOneWidget);
    await tester.tap(find.text('All lessons'));
    await settle(tester);
    await tester.ensureVisible(find.text('The five vowels'));
    await tester.pump();
    await tester.tap(find.text('The five vowels'));
    await settle(tester);
    expect(find.text('All lessons'), findsOneWidget);
  });

  testWidgets('a lesson can be opened with the keyboard', (tester) async {
    await open(tester, size: const Size(1440, 900));
    final disc = find.byType(LessonDisc).first;
    Focus.of(
      tester.element(find.descendant(of: disc, matching: find.text('あ'))),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(find.text('All lessons'), findsOneWidget);
  });

  testWidgets('the teacher waits at the next lesson only', (tester) async {
    await open(tester);
    expect(find.text('Start here'), findsOneWidget);
    expect(find.byType(Teacher), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('The T row, next lesson')),
      findsOneWidget,
    );
  });

  testWidgets('only places on the screen move', (tester) async {
    await open(tester);
    expect(times(tester), hasLength(6));
    expect(times(tester).first.isAnimating, isTrue);
    expect(times(tester).last.isAnimating, isFalse);
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -20000),
    );
    await settle(tester);
    expect(times(tester).first.isAnimating, isFalse);
    expect(times(tester).last.isAnimating, isTrue);
    // Nothing keeps moving behind another page.
    await tester.tap(find.text('Practice'));
    await settle(tester);
    expect(times(tester), isEmpty);
  });

  testWidgets('everything stands still with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester);
    expect(times(tester).map((time) => time.value), everyElement(0));
    expect(times(tester).any((time) => time.isAnimating), isFalse);
  });

  testWidgets('every stage fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, size: const Size(320, 640));
    for (final stage in ['Katakana', 'Words', 'Grammar', 'Kanji']) {
      await tester.tap(find.widgetWithText(ChoiceChip, stage));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: stage);
    }
  });
}
