import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/learn/presentation/pictures/word_picture.dart';
import 'package:tapzlingo/features/profile/data/drift_progress_transfer.dart';
import 'package:tapzlingo/features/stories/data/story_repository.dart';
import 'package:tapzlingo/features/stories/domain/story.dart';

import '../support/harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Map<String, dynamic> read(String name) =>
      jsonDecode(File('assets/content/$name.json').readAsStringSync())
          as Map<String, dynamic>;
  final stories = [
    for (final story in read('stories')['stories'] as List)
      Story.fromJson(story as Map<String, dynamic>),
  ];

  test('ids stay the same, as progress is saved under them', () {
    expect(stories.map((story) => story.id), [
      'snow', 'festival', 'eggs', 'cat', 'train', 'umbrella', //
    ]);
  });

  test('everything in a story can be drawn and is on the picture', () {
    final units = File('assets/content/curriculum.json').readAsStringSync();
    for (final story in stories) {
      expect(units, contains('"${story.unitId}"'));
      expect(hasPicture(story.coverPicture), isTrue);
      for (final panel in story.panels) {
        expect(panel.speaker, inInclusiveRange(0, panel.actors.length - 1));
        for (final actor in panel.actors) {
          expect(
            actor.who == StoryActor.teacher || hasPicture(actor.who),
            isTrue,
            reason: actor.who,
          );
          // On the narrowest phone a panel is 288 wide.
          expect(actor.x * 288 - actor.size / 2, greaterThan(-20));
          expect(actor.x * 288 + actor.size / 2, lessThan(308));
        }
      }
    }
  });

  test('each reading says what is written', () {
    final kanji = RegExp('[一-龯]+');
    String plain(String text) => text.replaceAll(' ', '');
    for (final panel in stories.expand((story) => story.panels)) {
      final line = panel.line;
      expect(kanji.hasMatch(line.reading), isFalse, reason: line.reading);
      expect(line.romaji, matches(RegExp(r"^[A-Za-z ,.!?'-]+$")));
      // Whatever is not kanji must be in the reading, in the same order.
      final parts = plain(line.japanese)
          .split(kanji)
          .map(RegExp.escape)
          .join('[ぁ-ん]+');
      expect(plain(line.reading), matches(RegExp('^(?:$parts)\$')));
    }
  });

  test('questions have one right answer of three', () {
    for (final story in stories) {
      expect(story.questions, hasLength(2));
      for (final question in story.questions) {
        expect(question.choices, hasLength(3));
        expect(question.choices.map((c) => c.text).toSet(), hasLength(3));
        expect(question.answer, inInclusiveRange(0, 2));
        final pictures = question.choices.map((c) => c.picture);
        expect(
          pictures.every((p) => p == null) || pictures.every(hasPicture),
          isTrue,
        );
      }
    }
  });

  test('read stories move to another device', () async {
    final (laptop, phone) = (memoryDatabase(), memoryDatabase());
    addTearDown(laptop.close);
    addTearDown(phone.close);
    await seed(laptop);
    await seed(phone);
    await StoryRepository(laptop, () => testNow).markRead('cat');
    await StoryRepository(phone, () => testNow).markRead('snow');
    DriftProgressTransfer at(AppDatabase db) =>
        DriftProgressTransfer(db, () => testNow);
    await at(phone).add(at(phone).read(await at(laptop).export()));
    expect(await StoryRepository(phone, () => testNow).watchRead().first, {
      'cat',
      'snow',
    });
  });
}
