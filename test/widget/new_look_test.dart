import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/design/app_theme.dart';
import 'package:tapzlingo/core/design/comic_shape.dart';
import 'package:tapzlingo/core/widgets/comic.dart';
import 'package:tapzlingo/features/learn/presentation/pictures/word_picture.dart';
import 'package:tapzlingo/features/learn/presentation/places/lesson_disc.dart';
import 'package:tapzlingo/features/lesson/domain/exercise.dart';
import 'package:tapzlingo/features/lesson/domain/lesson_session.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  testWidgets('pictures help with meanings, but never answer for the learner', (
    tester,
  ) async {
    await pumpApp(tester, db, speech: FakeSpeech(available: true));
    final robot = LessonRobot(tester);
    await robot.open('words-animals-1');
    final seen = <ExerciseKind>{};
    while (robot.session.phase != SessionPhase.finished) {
      final step = robot.session.current;
      final pictures = find.byType(WordPicture);
      if (step is Introduction) {
        expect(pictures, findsOneWidget);
      } else if (step is ChoiceExercise) {
        seen.add(step.kind);
        final isMeaning = step.choices.every((choice) => choice.word != null);
        // Beside the English only: on the choices or on the question.
        expect(
          pictures,
          findsNWidgets(
            isMeaning
                ? step.choices.length
                : step.promptWord != null
                ? 1
                : 0,
          ),
          reason: '${step.kind}',
        );
      } else {
        expect(pictures, findsNothing, reason: '$step');
      }
      if (step is Exercise) {
        await robot.answer(correct: true);
        await robot.press('Continue');
      } else {
        await robot.press('Got it');
      }
    }
    expect(seen, contains(ExerciseKind.multipleChoice));
  });

  testWidgets('Learn opens at the next lesson', (tester) async {
    await tester.runAsync(() async {
      await seed(db);
      await seedProgress(db);
    });
    await pumpApp(tester, db, size: const Size(390, 844));
    await tester.tap(find.text('Learn').last);
    await settle(tester);
    // The fourth lesson is far below the top of the page.
    expect(find.text('Start here').hitTestable(), findsOneWidget);
    expect(find.text('3 of 22 lessons finished').hitTestable(), findsNothing);
  });

  testWidgets('Learn stays at the top when the next lesson is there', (
    tester,
  ) async {
    await pumpApp(tester, db, size: const Size(390, 844));
    await tester.tap(find.text('Learn').last);
    await settle(tester);
    expect(find.text('0 of 22 lessons finished').hitTestable(), findsOneWidget);
    expect(find.byType(LessonDisc).first.hitTestable(), findsOneWidget);
  });

  testWidgets('buttons sink when they are pressed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Center(
          child: FilledButton(onPressed: () {}, child: const Text('Go')),
        ),
      ),
    );
    ComicShape shape() =>
        tester
                .widget<Material>(
                  find.descendant(
                    of: find.byType(FilledButton),
                    matching: find.byType(Material),
                  ),
                )
                .shape!
            as ComicShape;
    final label = tester.getCenter(find.text('Go'));
    expect(shape().sink, 0);
    final press = await tester.startGesture(label);
    await tester.pump(const Duration(milliseconds: 200));
    expect(shape().sink, shape().depth);
    expect(tester.getCenter(find.text('Go')).dy, label.dy + shape().depth);
    await press.up();
    await tester.pump(const Duration(milliseconds: 200));
    expect(shape().sink, 0);
  });

  testWidgets('no confetti flies with reduced motion', (tester) async {
    Future<int> frames({required bool still}) async {
      await tester.pumpWidget(
        MediaQuery(
          key: ValueKey(still),
          data: MediaQueryData(disableAnimations: still),
          child: const Confetti(),
        ),
      );
      var count = 0;
      while (tester.binding.hasScheduledFrame && count < 100) {
        await tester.pump(const Duration(milliseconds: 100));
        count++;
      }
      return count;
    }

    expect(await frames(still: true), lessThan(2));
    expect(await frames(still: false), greaterThan(5));
  });
}
