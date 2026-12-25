import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/learn/presentation/stamps/travel_book_page.dart';
import 'package:tapzlingo/features/learn/presentation/stamps/unit_stamp.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  final unit =
      ((jsonDecode(File('assets/content/curriculum.json').readAsStringSync())
                  as Map<String, dynamic>)['units']
              as List)
          .cast<Map<String, dynamic>>()
          .first;
  final lessons = [
    for (final lesson in unit['lessons'] as List)
      (lesson as Map<String, dynamic>)['id'] as String,
  ];

  /// Finishes the unit up to its last lesson, one each day before today.
  Future<void> almostFinish(WidgetTester tester, {bool all = false}) =>
      tester.runAsync(() async {
        await seed(db);
        for (final (index, id) in lessons.indexed) {
          if (!all && index == lessons.length - 1) break;
          await progressAt(
            db,
            testNow.subtract(Duration(days: lessons.length - index)),
          ).recordLessonCompletion(lessonId: id, xp: 10, accuracy: 0.9);
        }
      });

  testWidgets('the last lesson of a unit earns its stamp, once', (
    tester,
  ) async {
    await almostFinish(tester);
    await pumpApp(tester, db, size: const Size(390, 844));
    final robot = LessonRobot(tester);
    await robot.open(lessons.last);
    await robot.playToEnd();
    expect(find.byType(NewStampCard), findsOneWidget);
    expect(find.text('New stamp!'), findsOneWidget);

    robot.router.go('/learn/travel-book');
    await settle(tester);
    expect(find.text('1 of 37 stamps collected'), findsOneWidget);

    await robot.open(lessons.last);
    await robot.playToEnd();
    expect(find.byType(NewStampCard), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a stamp shows its place and day', (tester) async {
    await almostFinish(tester, all: true);
    final speech = FakeSpeech(available: true);
    await pumpApp(tester, db, speech: speech);
    LessonRobot(tester).router.go('/learn');
    await settle(tester);
    expect(find.byType(UnitStamp), findsOneWidget);
    await tester.tap(find.text('Travel book'));
    await settle(tester);
    await tester.tap(find.byType(UnitStamp));
    await settle(tester);
    // Yesterday, when the last lesson was finished.
    expect(find.textContaining('Collected on'), findsOneWidget);
    expect(find.textContaining('16'), findsWidgets);
    await tester.tap(find.byIcon(Icons.volume_up_rounded));
    await settle(tester);
    expect(speech.spoken, hasLength(1));
    await tester.tap(find.text('Close'));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('an empty place opens the next lesson of its unit', (
    tester,
  ) async {
    await almostFinish(tester);
    await pumpApp(tester, db);
    final robot = LessonRobot(tester);
    robot.router.go('/learn/travel-book');
    await settle(tester);
    expect(find.byType(UnitStamp), findsNothing);
    expect(
      find.text('${lessons.length - 1} of ${lessons.length} lessons'),
      findsOneWidget,
    );
    await tester.tap(find.byType(EmptyStamp).first);
    await settle(tester);
    expect(robot.router.state.uri.path, '/learn/lesson/${lessons.last}');
  });
}
