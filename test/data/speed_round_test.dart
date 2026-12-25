import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/utils/local_date.dart';
import 'package:tapzlingo/features/learn/data/drift_curriculum_repository.dart';
import 'package:tapzlingo/features/practice/data/drift_review_repository.dart';
import 'package:tapzlingo/features/practice/data/speed_record_repository.dart';
import 'package:tapzlingo/features/practice/domain/practice_book.dart';
import 'package:tapzlingo/features/practice/domain/speed_round.dart';
import 'package:tapzlingo/features/profile/data/drift_progress_transfer.dart';

import '../support/harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // One test moves progress between two devices.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  setUp(() async {
    db = memoryDatabase();
    await seed(db);
  });
  tearDown(() => db.close());

  /// What there is to ask once these lessons are finished.
  Future<PracticeBook> bookAfter(bool Function(String lesson) finished) async {
    for (final lesson in await db.select(db.lessons).get()) {
      if (!finished(lesson.id)) continue;
      await db
          .into(db.lessonProgress)
          .insert(
            LessonProgressCompanion.insert(
              lessonId: lesson.id,
              firstCompletedOn: '2026-06-01',
              bestAccuracy: 1,
              completions: 1,
              updatedAt: testNow,
            ),
          );
    }
    final reviews = DriftReviewRepository(db, () => testNow);
    await reviews.enrol(LocalDate.from(testNow));
    return PracticeBook.from(
      await DriftCurriculumRepository(
        db,
        rootBundle,
        () => testNow,
      ).watchCourse().first,
      await reviews.watchAll().first,
    );
  }

  test('one lesson is enough to play, none or sentences are not', () async {
    expect(SpeedDeck(const PracticeBook([]), Random(1)).canPlay, isFalse);
    final sentences = await bookAfter((id) => id == 'grammar-ga');
    expect(sentences.entries, isNotEmpty);
    expect(SpeedDeck(sentences, Random(1)).canPlay, isFalse);
    expect(
      SpeedDeck(await bookAfter((id) => id == 'hira-a'), Random(1)).canPlay,
      isTrue,
    );
  });

  test('every question has four answers and only one is right', () async {
    final book = await bookAfter((_) => true);
    final askable = {
      for (final entry in book.entries)
        if (entry.sentence == null) entry.speech,
    };
    final deck = SpeedDeck(book, Random(3));
    final asked = <String>{};
    final both = <String>{};
    final count = book.entries.where((e) => e.sentence == null).length;
    for (var i = 0; i < count; i++) {
      final question = deck.next();
      final item = question.item;
      asked.add(item.speech);
      final meanings = [for (final choice in question.choices) choice.meaning];
      expect(meanings.toSet(), hasLength(4), reason: item.japanese);
      expect(question.choices[question.answer], same(item));
      for (final choice in question.choices) {
        expect(choice.isCharacter, item.isCharacter);
        if (choice == item) continue;
        expect(choice.japanese, isNot(item.japanese));
        final words = choice.meaning.toLowerCase().split(' ').toSet();
        if (words.intersection(item.meaning.toLowerCase().split(' ').toSet())
            case final shared when shared.isNotEmpty) {
          both.add('${item.japanese}: $meanings');
        }
      }
      if (!item.isCharacter) {
        expect(meanings, everyElement(matches(RegExp('^[A-Z]'))));
      }
    }
    expect(both, isEmpty);
    expect(asked, askable, reason: 'everything comes by once');
  });

  test('XP is worth no more than other practice', () {
    int xp(int right) => SpeedResult(right: right, missed: const []).xp;
    expect([0, 1, 2, 3, 9, 40].map(xp), [0, 1, 1, 2, 5, 5]);
  });

  test('the best score stays, also when progress is moved', () async {
    SpeedRecordRepository record(AppDatabase db, [int days = 0]) =>
        SpeedRecordRepository(db, () => testNow.add(Duration(days: days)));
    expect(await record(db).watch().first, 0);
    await record(db).save(12);
    await record(db).save(7);
    expect(await record(db).watch().first, 12);

    final phone = memoryDatabase();
    addTearDown(phone.close);
    await seed(phone);
    await record(phone, 1).save(9);
    Future<void> move(AppDatabase from, AppDatabase to) async {
      DriftProgressTransfer at(AppDatabase db) =>
          DriftProgressTransfer(db, () => testNow);
      final file = await at(from).export();
      expect(utf8.decode(file), contains(SpeedRecordRepository.key));
      await at(to).add(at(to).read(file));
    }

    await move(phone, db);
    expect(await record(db).watch().first, 12);
    await move(db, phone);
    expect(await record(phone).watch().first, 12);
  });
}
