@Tags(['screens'])
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/app/bootstrap.dart';
import 'package:tapzlingo/core/widgets/teacher.dart';
import 'package:tapzlingo/features/learn/data/drift_curriculum_repository.dart';
import 'package:tapzlingo/features/lesson/domain/exercise.dart';
import 'package:tapzlingo/features/lesson/domain/lesson_session.dart';
import 'package:tapzlingo/features/practice/domain/practice_book.dart';
import 'package:tapzlingo/features/profile/data/drift_learner_repository.dart';
import 'package:tapzlingo/features/profile/domain/learner.dart';
import 'package:tapzlingo/features/stories/data/story_repository.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';
import '../support/speed_robot.dart';

/// Pictures load outside the test clock, so a lesson's is fetched first.
Future<void> loadTeacher(WidgetTester tester) => tester.runAsync(
  () =>
      precacheImage(Teacher.picture, tester.element(find.byType(MaterialApp))),
);

/// Renders real screens with the real fonts and pictures. Refresh with:
///   flutter test --tags screens --update-goldens
void main() {
  setUpAll(() async {
    Future<void> load(String family, List<String> paths) {
      final loader = FontLoader(family);
      for (final path in paths) {
        loader.addFont(
          File(path).readAsBytes().then((b) => ByteData.sublistView(b)),
        );
      }
      return loader.load();
    }

    await load('Nunito', ['assets/fonts/Nunito.ttf']);
    await load('MPLUSRounded1c', [
      'assets/fonts/MPLUSRounded1c-Regular.ttf',
      'assets/fonts/MPLUSRounded1c-Bold.ttf',
    ]);
    final flutter = Platform.environment['FLUTTER_ROOT']!;
    await load('MaterialIcons', [
      '$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  });

  const light = ThemeChoice.light;
  const dark = ThemeChoice.dark;
  const phone = Size(390, 844);
  const desktop = Size(1440, 1000);

  // Name, window size, theme, with progress or not, and what to tap first.
  for (final (name, size, theme, progress, path) in const [
    ('phone_new', Size(390, 1900), light, false, <String>[]),
    ('phone_dark', Size(390, 1900), dark, true, <String>[]),
    ('tablet', Size(820, 1500), light, true, <String>[]),
    ('desktop', desktop, light, true, <String>[]),
    ('desktop_dark', desktop, dark, true, <String>[]),
    ('desktop_learn', desktop, light, true, ['Learn']),
    ('desktop_words', desktop, light, true, ['Learn', 'Words']),
    ('desktop_chart', Size(1440, 2500), light, true, ['go:/learn/chart']),
    ('phone_conversations', phone, dark, true, ['Learn', 'Conversations']),
    ('desktop_conversations', desktop, light, true, ['Learn', 'Conversations']),
    ('phone_kanji', phone, light, true, ['Learn', 'Kanji']),
    ('phone_grammar', phone, light, true, ['Learn', 'Grammar']),
    ('desktop_grammar', desktop, dark, true, ['Learn', 'Grammar']),
    ('phone_learn', Size(390, 2700), light, true, ['Learn']),
    ('phone_learn_dark', Size(390, 2700), dark, true, ['Learn', 'Words']),
    ('tablet_learn', Size(820, 1500), light, true, ['go:/learn', 'Katakana']),
    ('phone_narrow', Size(320, 640), light, true, ['Learn']),
    ('phone_chart_chosen', phone, light, true, ['go:/learn/chart', 'き']),
    ('phone_chart', Size(390, 2640), light, true, ['go:/learn/chart']),
    ('phone_words', Size(390, 1200), dark, true, ['go:/learn/words']),
    (
      'desktop_word_search',
      desktop,
      light,
      true,
      ['go:/learn/words', 'search:my'],
    ),
    (
      'phone_word_search',
      Size(390, 1200),
      light,
      true,
      ['go:/learn/words', 'search:station'],
    ),
    ('phone_practice', Size(390, 1680), light, true, ['Practice']),
    ('desktop_practice', desktop, dark, true, ['Practice']),
    ('phone_profile', Size(390, 1350), dark, true, ['Profile']),
    ('desktop_profile', desktop, light, true, ['Profile']),
    ('phone_settings', Size(390, 1850), light, true, ['Profile', 'Settings']),
    ('phone_leaderboard', Size(390, 1100), light, true, ['Leaderboard']),
    ('desktop_leaderboard', desktop, dark, true, ['Leaderboard']),
    ('phone_attendance', Size(390, 1900), light, true, ['Calendar']),
    ('desktop_attendance', desktop, light, true, ['Calendar']),
    ('phone_achievements', Size(390, 1400), dark, true, ['Profile', 'See all']),
    (
      'phone_lesson',
      phone,
      light,
      false,
      ['go:/learn/chart', 'あ', 'Open lesson'],
    ),
  ]) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      final db = memoryDatabase();
      await tester.runAsync(() async {
        await seed(db);
        await DriftLearnerRepository(db, () => testNow).setTheme(theme);
        if (progress) await seedProgress(db);
      });
      await pumpApp(
        tester,
        db,
        size: size,
        speech: FakeSpeech(available: name == 'phone_chart_chosen'),
      );
      for (final label in path) {
        if (label.startsWith('search:')) {
          await tester.enterText(find.byType(TextField), label.substring(7));
        } else if (label.startsWith('go:')) {
          LessonRobot(tester).router.go(label.substring(3));
        } else {
          await tester.tap(find.text(label).last);
        }
        await settle(tester);
      }
      await tester.runAsync(() async {
        for (final element in find.byType(Image).evaluate()) {
          await precacheImage((element.widget as Image).image, element);
        }
      });
      await settle(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('images/$name.png'),
      );
      debugDisableShadows = true;
    });
  }

  // Two finished units, and each story from its first picture to its last.
  for (final (name, size, theme, path) in const [
    ('phone_travel_book', Size(390, 1500), light, '/learn/travel-book'),
    ('desktop_travel_book', desktop, dark, '/learn/travel-book'),
    ('phone_learn_stamp', phone, light, '/learn'),
    ('phone_stories', Size(390, 2100), light, '/learn/stories'),
    ('desktop_stories', desktop, dark, '/learn/stories'),
    ('story_snow', Size(390, 2700), light, '/story/snow'),
    ('story_festival', Size(390, 2700), dark, '/story/festival'),
    ('story_eggs', Size(390, 2700), light, '/story/eggs'),
    ('story_cat', Size(390, 2700), light, '/story/cat'),
    ('story_train', Size(390, 2700), light, '/story/train'),
    ('story_umbrella', Size(390, 2700), dark, '/story/umbrella'),
    ('story_question', phone, light, '/story/snow'),
    ('story_end', phone, light, '/story/snow'),
    ('play_new_stamp', phone, light, '/play'),
  ]) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      final db = memoryDatabase();
      late List<String> last;
      await tester.runAsync(() async {
        await seed(db);
        final course = await DriftCurriculumRepository(
          db,
          rootBundle,
          () => testNow,
        ).watchCourse().first;
        last = [for (final l in course.units[1].lessons) l.id];
        for (final lesson in course.units.take(2).expand((u) => u.lessons)) {
          if (name == 'play_new_stamp' && lesson.id == last.last) break;
          await progressAt(
            db,
            testNow,
          ).recordLessonCompletion(lessonId: lesson.id, xp: 10, accuracy: 0.9);
        }
        await StoryRepository(db, () => testNow).markRead('snow');
        await DriftLearnerRepository(db, () => testNow).setTheme(theme);
      });
      await pumpApp(tester, db, size: size);
      await loadTeacher(tester);
      final robot = LessonRobot(tester);
      if (name == 'play_new_stamp') {
        await robot.open(last.last);
        await robot.playToEnd();
      } else {
        robot.router.go(path);
        await settle(tester);
      }
      if (name.startsWith('story_')) {
        for (var i = 0; i < 7; i++) {
          await robot.press('Next');
        }
      }
      if (name == 'story_question' || name == 'story_end') {
        await robot.press('Two questions');
        await tester.tap(find.text('Snow'));
        await settle(tester);
      }
      if (name == 'story_end') {
        await robot.press('Continue');
        await tester.tap(find.text('Tea'));
        await tester.pump();
        await robot.press('Continue');
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('images/$name.png'),
      );
      debugDisableShadows = true;
    });
  }

  testWidgets('phone_startup', (tester) async {
    debugDisableShadows = false;
    final db = memoryDatabase();
    // Never finishes, which holds the app on its start-up screen.
    await pumpApp(
      tester,
      db,
      size: const Size(390, 844),
      overrides: [
        bootstrapProvider.overrideWith((_) => Completer<void>().future),
      ],
    );
    await tester.runAsync(() async {
      final image = find.byType(Image).evaluate().single;
      await precacheImage((image.widget as Image).image, image);
    });
    await settle(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('images/phone_startup.png'),
    );
    debugDisableShadows = true;
  });

  // One picture of every kind of question, reached by playing a real lesson.
  for (final (lesson, kinds) in const [
    (
      'hira-a',
      [
        ExerciseKind.multipleChoice,
        ExerciseKind.match,
        ExerciseKind.pickCharacter,
        ExerciseKind.listen,
      ],
    ),
    (
      'words-animals-1',
      [
        ExerciseKind.fillBlank,
        ExerciseKind.arrange,
        ExerciseKind.translate,
        ExerciseKind.type,
      ],
    ),
  ]) {
    for (final kind in kinds) {
      final wide = kind == ExerciseKind.arrange;
      testWidgets('play_${kind.name}', (tester) async {
        debugDisableShadows = false;
        final db = memoryDatabase();
        await pumpApp(
          tester,
          db,
          size: wide ? desktop : phone,
          speech: FakeSpeech(available: true),
        );
        await loadTeacher(tester);
        final robot = LessonRobot(tester);
        await robot.open(lesson);
        await robot.playUntil(kind);
        // Half show an answer being checked, the rest the bare question.
        if (kind.index.isEven) await robot.answer(correct: false);
        await settle(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('images/play_${kind.name}.png'),
        );
        debugDisableShadows = true;
      });
    }
  }

  for (final (lesson, name, kind) in const [
    ('hira-small-tsu', 'play_sound_explained', null),
    ('hira-small-tsu', 'play_sound_spell', ExerciseKind.spell),
    ('kata-long', 'play_sound_type', ExerciseKind.type),
  ]) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      final db = memoryDatabase();
      await pumpApp(
        tester,
        db,
        size: phone,
        speech: FakeSpeech(available: true),
      );
      await loadTeacher(tester);
      final robot = LessonRobot(tester);
      await robot.open(lesson);
      if (kind != null) await robot.playUntil(kind);
      if (kind == ExerciseKind.spell) await robot.answer(correct: false);
      await settle(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('images/$name.png'),
      );
      debugDisableShadows = true;
    });
  }

  for (final flipped in [false, true]) {
    final name = flipped ? 'play_flashcard_back' : 'play_flashcard_front';
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      final db = memoryDatabase();
      await tester.runAsync(() async {
        await seed(db);
        await progressAt(db, testNow).recordLessonCompletion(
          lessonId: 'words-animals-1',
          xp: 10,
          accuracy: 1,
        );
      });
      await pumpApp(
        tester,
        db,
        size: phone,
        speech: FakeSpeech(available: true),
      );
      await loadTeacher(tester);
      final robot = LessonRobot(tester);
      await robot.openPractice(PracticeMode.flashcards);
      if (flipped) await robot.press('Show answer');
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('images/$name.png'),
      );
      debugDisableShadows = true;
    });
  }

  for (final (name, kind) in const [
    ('play_word_introduction', null),
    ('play_word_pictures', ExerciseKind.multipleChoice),
    ('play_pair_introduction', null),
    ('play_pair_choice', ExerciseKind.pickCharacter),
    ('play_talk_read', null),
    ('play_talk_reply', ExerciseKind.reply),
    ('play_kanji_introduction', null),
    ('play_kanji_writing', ExerciseKind.write),
    ('play_grammar_explanation', null),
    ('play_grammar_gap', ExerciseKind.fillBlank),
    ('play_grammar_change', ExerciseKind.change),
  ]) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      final db = memoryDatabase();
      await pumpApp(tester, db, size: phone);
      await loadTeacher(tester);
      final robot = LessonRobot(tester);
      await robot.open(switch (name) {
        _ when name.contains('grammar') => 'grammar-masen',
        _ when name.contains('kanji') => 'kanji-week-1',
        _ when name.contains('talk') => 'talk-directions',
        _ when name.contains('word') => 'words-animals-1',
        _ => 'hira-kya',
      });
      if (kind != null) await robot.playUntil(kind);
      if (kind == ExerciseKind.fillBlank) await robot.answer(correct: false);
      if (robot.session.current case final WritingExercise exercise) {
        await robot.draw(exercise.strokes.first);
        await tester.tap(find.text('Show this stroke'));
        await tester.pump();
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('images/$name.png'),
      );
      debugDisableShadows = true;
    });
  }

  for (final (name, size) in const [
    ('play_teacher_beside', Size(1366, 640)),
    ('play_teacher_above', phone),
    ('play_teacher_face', Size(320, 640)),
  ]) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      await pumpApp(tester, memoryDatabase(), size: size);
      await loadTeacher(tester);
      final robot = LessonRobot(tester);
      await robot.open('hira-ka');
      while (robot.session.streak < LessonSession.flowerEvery - 1 ||
          robot.session.current is! Exercise) {
        await robot.step();
      }
      await robot.answer();
      await settle(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('images/$name.png'),
      );
      debugDisableShadows = true;
    });
  }

  for (final (name, theme) in const [
    ('speed_ready', light),
    ('speed_playing', dark),
    ('speed_finished', light),
  ]) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      final db = memoryDatabase();
      await tester.runAsync(() async {
        await seed(db);
        await seedProgress(db);
        await DriftLearnerRepository(db, () => testNow).setTheme(theme);
      });
      await pumpApp(tester, db, size: phone);
      await loadTeacher(tester);
      unawaited(LessonRobot(tester).router.push('/speed'));
      await settle(tester);
      if (name != 'speed_ready') {
        await tester.tap(find.text('Start'));
        await tester.pump();
        await tester.pump();
        final robot = SpeedRobot(tester);
        for (var i = 0; i < 7; i++) {
          await robot.answer(right: i != 3);
        }
        if (name == 'speed_playing') {
          await tester.pump(const Duration(seconds: 20));
          await robot.tap(right: false);
        } else {
          await robot.runOut();
        }
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('images/$name.png'),
      );
      debugDisableShadows = true;
    });
  }

  testWidgets('play_finished', (tester) async {
    debugDisableShadows = false;
    final db = memoryDatabase();
    await pumpApp(tester, db, size: phone);
    await loadTeacher(tester);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playToEnd();
    await tester.runAsync(() async {
      final image = find.byType(Image).evaluate().single;
      await precacheImage((image.widget as Image).image, image);
    });
    await settle(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('images/play_finished.png'),
    );
    debugDisableShadows = true;
  });
}
