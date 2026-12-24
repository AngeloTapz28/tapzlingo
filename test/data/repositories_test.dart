import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/utils/local_date.dart';
import 'package:tapzlingo/features/gamification/data/drift_attendance_repository.dart';
import 'package:tapzlingo/features/learn/data/drift_curriculum_repository.dart';
import 'package:tapzlingo/features/learn/domain/course.dart';
import 'package:tapzlingo/features/profile/data/drift_learner_repository.dart';
import 'package:tapzlingo/features/profile/domain/learner.dart';

import '../support/harness.dart';

class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.curriculum);
  final String curriculum;

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      key.endsWith('curriculum.json') ? curriculum : '{"words":[]}';

  @override
  Future<ByteData> load(String key) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('with an in-memory database', () {
    late AppDatabase db;
    setUp(() async {
      db = memoryDatabase();
      await seed(db);
    });
    tearDown(() => db.close());

    DriftCurriculumRepository curriculum([AssetBundle? bundle]) =>
        DriftCurriculumRepository(db, bundle ?? rootBundle, () => testNow);

    test('the bundled curriculum loads in order', () async {
      final course = await curriculum().watchCourse().first;
      expect(
        course.lessons.map((lesson) => lesson.number),
        List.generate(104, (i) => i + 1),
      );
      expect(course.current?.id, 'hira-a');
      expect(course.unitsIn(Stage.hiragana), hasLength(6));
      expect(course.unitsIn(Stage.katakana), hasLength(6));
      expect(course.unitsIn(Stage.words), hasLength(10));
      final dog = course.lessonById('words-animals-1')!.words.first;
      expect((dog.japanese, dog.reading, dog.english), ('犬', 'いぬ', 'Dog'));
      expect(dog.example?.romaji, 'Inu ga nihiki imasu.');
    });

    test('grammar lessons load with their sentences and changes', () async {
      final course = await curriculum().watchCourse().first;
      expect(course.unitsIn(Stage.grammar), hasLength(3));
      final past = course.lessonById('grammar-mashita')!.grammar!;
      expect(past.symbol, 'ました');
      expect(past.sentences.map((s) => s.id).first, 'mashita-1');
      expect(past.sentences.first.wrong, ['みます', 'みません', 'です']);
      expect(past.changes, hasLength(4));
      final no = course.lessonById('grammar-ja-arimasen')!.grammar!;
      expect(no.changes.first.also, contains('がくせい では ありません'));
    });

    test('sound lessons load with their misspellings', () async {
      final course = await curriculum().watchCourse().first;
      final stop = course.lessonById('hira-small-tsu')!.sound!;
      expect(stop.symbol, 'っ');
      expect(stop.words, hasLength(6));
      final stamp = stop.words.first;
      expect((stamp.japanese, stamp.romaji), ('きって', 'kitte'));
      expect(stamp.wrong.map((w) => '${w.japanese} ${w.romaji}'), [
        'きて kite',
        'きつて kitsute',
        'きいて kiite',
      ]);
    });

    test('kanji load with readings, words and level', () async {
      final course = await curriculum().watchCourse().first;
      expect(course.unitsIn(Stage.kanji), hasLength(4));
      final day = course.lessonById('kanji-week-1')!.kanji.first;
      expect((day.character, day.level), ('日', 'N5'));
      expect(day.on, ['ニチ', 'ジツ']);
      expect(day.kun, ['ひ', 'か']);
      expect(day.words.map((word) => word.reading), ['にほん', 'にちようび']);
      final spirit = course.lessonById('kanji-nature')!.kanji.last;
      expect(spirit.character, '気');
      expect(spirit.kun, isEmpty);
    });

    test('conversations load with speakers and word meanings', () async {
      final course = await curriculum().watchCourse().first;
      expect(course.unitsIn(Stage.conversations), hasLength(3));
      final talk = course.lessonById('talk-directions')!.dialogue!;
      expect(talk.partner, 'Passerby');
      expect(talk.lines.map((line) => line.isLearner).take(3), [
        true,
        false,
        true,
      ]);
      final side = talk.lines[2].sentence;
      expect(side.reviewId, 'talk:directions-3');
      expect(side.wrong, ['ひだりがわ', 'うえ', 'した']);
      expect(side.meanings['ひだりがわ'], 'the left side');
    });

    test('importing twice changes nothing', () async {
      await curriculum().syncBundledContent();
      expect((await db.select(db.lessons).get()).length, 104);
    });

    test('a newer curriculum replaces content but keeps progress', () async {
      await progressAt(
        db,
        testNow,
      ).recordLessonCompletion(lessonId: 'hira-a', xp: 10, accuracy: 1);
      await curriculum(
        _FakeBundle(
          '{"version":99,"course":{"id":"c","title":"New"},"units":[{"id":"u","stage":"hiragana",'
          '"title":"U","subtitle":"s","lessons":[{"id":"hira-a","title":'
          '"Renamed","subtitle":"s","xp":10,"script":"hiragana",'
          '"kana":[["あ","a"]]}]}]}',
        ),
      ).syncBundledContent();
      final course = await curriculum().watchCourse().first;
      expect(course.lessons.single.title, 'Renamed');
      expect(course.lessons.single.isComplete, isTrue);
      expect(await progressAt(db, testNow).watchTotalXp().first, 20);
    });

    test('new lessons join an older course without losing anything', () async {
      // As if saved before the voiced lessons existed.
      await db.customStatement(
        "DELETE FROM kana_characters WHERE lesson_id GLOB 'hira-[gzdbp]a'",
      );
      await db.customStatement(
        "UPDATE settings SET value = '3' WHERE key = 'content_version'",
      );
      final before = await db.select(db.lessons).get();
      for (final lesson in before.where((l) => l.unitId != 'hira-4').take(15)) {
        await progressAt(
          db,
          testNow,
        ).recordLessonCompletion(lessonId: lesson.id, xp: 10, accuracy: 0.5);
      }
      final xp = await progressAt(db, testNow).watchTotalXp().first;
      await curriculum().syncBundledContent();
      final course = await curriculum().watchCourse().first;
      expect(course.completed, 15);
      expect(course.lessonById('hira-ga')!.kana, hasLength(5));
      expect(course.current?.id, 'hira-ga');
      expect(await progressAt(db, testNow).watchTotalXp().first, xp);
    });

    test('a broken curriculum leaves the old one in place', () async {
      await expectLater(
        curriculum(
          _FakeBundle(
            '{"version":99,"course":{"id":"c","title":"New"},'
            '"units":[{"id":"u"}]}',
          ),
        ).syncBundledContent(),
        throwsA(anything),
      );
      final course = await curriculum().watchCourse().first;
      expect(course.lessons, hasLength(104));
    });

    test('completing a lesson updates XP, streak, activity and path', () async {
      final progress = progressAt(db, testNow);
      await progress.recordLessonCompletion(
        lessonId: 'hira-a',
        xp: 10,
        accuracy: 0.8,
      );
      final today = LocalDate.from(testNow);
      final activity = await progress.watchActivity(today).first;
      expect(await progress.watchTotalXp().first, 10);
      final card = await DriftAttendanceRepository(db, () => testNow).load();
      expect(card.lessonDays, {today});
      expect((activity.lessons, activity.xp, activity.newItems), (1, 10, 5));
      final course = await curriculum().watchCourse().first;
      expect(course.current?.id, 'hira-ka');
      final recent = await progress.watchRecentItems().first;
      expect(recent.map((k) => k.japanese).join(), 'あいうえお');
    });

    test('recent words and kanji know how they are said', () async {
      final progress = progressAt(db, testNow);
      for (final (lesson, japanese, speech) in [
        ('hira-a', 'あ', 'あ'),
        ('words-food-2', '水', 'みず'),
        ('kanji-week-1', '水', 'みず'),
      ]) {
        await progress.recordLessonCompletion(
          lessonId: lesson,
          xp: 10,
          accuracy: 1,
        );
        final recent = await progress.watchRecentItems(limit: 100).first;
        expect(
          recent
              .where((item) => item.japanese == japanese)
              .map((i) => i.speech),
          everyElement(speech),
        );
        expect(recent.map((item) => item.japanese), contains(japanese));
      }
    });

    test('repeating a lesson keeps the best score and first date', () async {
      final next = testNow.add(const Duration(days: 1));
      await progressAt(
        db,
        testNow,
      ).recordLessonCompletion(lessonId: 'hira-a', xp: 10, accuracy: 0.9);
      await progressAt(
        db,
        next,
      ).recordLessonCompletion(lessonId: 'hira-a', xp: 10, accuracy: 0.5);
      final row = await db.select(db.lessonProgress).getSingle();
      expect(row.bestAccuracy, 0.9);
      expect(row.completions, 2);
      expect(row.firstCompletedOn, '2026-06-17');
      final activity = await progressAt(
        db,
        next,
      ).watchActivity(LocalDate.from(next)).first;
      expect(activity.newItems, 0);
      // Half XP for the repeat.
      expect((activity.studyXp, activity.xp), (5, 5));
    });
  });

  test('everything survives closing and reopening the app', () async {
    final folder = await Directory.systemTemp.createTemp('tapzlingo_test');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/db.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await seed(db);
    final learner = DriftLearnerRepository(db, () => testNow);
    await learner.rename('Aki');
    await learner.setTheme(ThemeChoice.dark);
    await learner.setGoal(DailyGoal.intense);
    await seedProgress(db);
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    await seed(db); // The app does this at every start.
    final reopened = DriftLearnerRepository(db, () => testNow);
    expect((await reopened.watchProfile().first).name, 'Aki');
    final settings = await reopened.watchSettings().first;
    expect(settings.theme, ThemeChoice.dark);
    expect(settings.goal, DailyGoal.intense);
    final progress = progressAt(db, testNow);
    expect(await progress.watchTotalXp().first, 65);
    final card = await DriftAttendanceRepository(db, () => testNow).load();
    expect(card.lessonDays, hasLength(4));
    await db.close();
    // The only test on a real disk. Flushed writes can stall for seconds while
    // the rest of the suite is starting, so it gets more than the usual limit.
  }, timeout: const Timeout(Duration(minutes: 2)));
}
