import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/features/audio/data/recorded_speech_player.dart';
import 'package:tapzlingo/features/audio/domain/speech_player.dart';
import 'package:tapzlingo/features/learn/data/drift_curriculum_repository.dart';
import 'package:tapzlingo/features/learn/domain/course.dart';
import 'package:tapzlingo/features/lesson/domain/exercise.dart';
import 'package:tapzlingo/features/lesson/domain/lesson_builder.dart';

import '../support/harness.dart';

class _Bundle extends CachingAssetBundle {
  _Bundle(this.recordings);
  final List<Map<String, String>> recordings;

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(utf8.encode(jsonEncode({'recordings': recordings})));
}

const _neko = {
  'text': 'ねこ',
  'file': 'neko.mp3',
  'speaker': 'Aki',
  'source': 'Test',
  'license': 'CC0',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Course course;
  setUpAll(() async {
    final db = memoryDatabase();
    await seed(db);
    course = await DriftCurriculumRepository(
      db,
      rootBundle,
      () => testNow,
    ).watchCourse().first;
    await db.close();
  });

  test('every listed recording exists and matches something taught', () async {
    final spoken = {
      for (final lesson in course.lessons) ...[
        for (final kana in lesson.kana) kana.character,
        for (final word in lesson.words) ...[
          word.speech,
          ?word.example?.japanese,
        ],
        for (final sentence in lesson.sentences) sentence.text.japanese,
        for (final word in lesson.sound?.words ?? const <SoundWord>[])
          word.japanese,
        for (final kanji in lesson.kanji)
          for (final word in kanji.words) word.speech,
      ],
    };
    for (final recording in (await loadRecordings(rootBundle)).values) {
      expect(spoken, contains(recording.text));
      final file = File('assets/audio/recordings/${recording.file}');
      expect(file.existsSync(), isTrue, reason: recording.file);
    }
  });

  test('no recording is long, and none is left without a use', () async {
    final recordings = await loadRecordings(rootBundle);
    final used = {for (final r in recordings.values) r.file, 'recordings.json'};
    for (final file in Directory('assets/audio/recordings').listSync()) {
      expect(used, contains(file.uri.pathSegments.last));
      if (!file.path.endsWith('.wav')) continue;
      final bytes = (file as File).readAsBytesSync();
      final data = ByteData.sublistView(bytes);
      expect(ascii.decode(bytes.sublist(0, 4)), 'RIFF');
      final seconds =
          data.getUint32(40, Endian.little) /
          2 /
          data.getUint32(24, Endian.little);
      expect(seconds, inInclusiveRange(0.12, 2), reason: file.path);
      final loudest = [
        for (var at = 44; at < bytes.length; at += 2)
          data.getInt16(at, Endian.little).abs(),
      ].reduce(max);
      expect(loudest, greaterThan(6000), reason: file.path);
    }
  });

  test('a recording without a full credit is refused', () async {
    for (final field in _neko.keys) {
      await expectLater(
        loadRecordings(
          _Bundle([
            {..._neko}..remove(field),
          ]),
        ),
        throwsFormatException,
        reason: field,
      );
    }
  });

  test('recordings work without a device voice, and say who speaks', () async {
    final fallback = FakeSpeech();
    final player = RecordedSpeechPlayer(_Bundle([_neko]), fallback);
    final coverage = await player.load();
    expect(coverage.canSay('ねこ'), isTrue);
    expect(coverage.canSay('いぬ'), isFalse);
    expect(coverage.describe('ねこ'), 'Recorded by Aki');
  });

  test('without a recording, the device voice speaks', () async {
    final fallback = FakeSpeech(available: true);
    final player = RecordedSpeechPlayer(_Bundle([_neko]), fallback);
    final coverage = await player.load();
    expect(coverage.canSay('いぬ'), isTrue);
    expect(coverage.describe('いぬ'), contains('computer voice'));
    await player.speak('いぬ', slowly: true);
    expect(fallback.spoken, ['いぬ']);
    expect(fallback.slow, ['いぬ']);
  });

  test('recordings are credited on the licence page', () async {
    final entries = await recordingLicenses(_Bundle([_neko])).toList();
    final text = entries.single.paragraphs.map((p) => p.text).join(' ');
    expect(text, allOf(contains('Aki'), contains('CC0')));
  });

  test('each sound effect is a short, audible WAV file', () {
    for (final effect in SoundEffect.values) {
      final bytes = File('assets/audio/effects/${effect.name}.wav')
          .readAsBytesSync();
      expect(ascii.decode(bytes.sublist(0, 4)), 'RIFF');
      final data = ByteData.sublistView(bytes);
      final seconds = data.getUint32(40, Endian.little) / 2 / 44100;
      expect(seconds, inInclusiveRange(0.2, 1.2), reason: effect.name);
      final loudest = [
        for (var at = 44; at < bytes.length; at += 2)
          data.getInt16(at, Endian.little).abs(),
      ].reduce(max);
      expect(loudest, inInclusiveRange(8000, 24000), reason: effect.name);
    }
  });

  test('every question can be heard afterwards, with the right words', () {
    for (final lesson in course.lessons) {
      final steps = LessonBuilder(
        course: course,
        lesson: lesson,
        random: Random(1),
        canSay: (_) => true,
      ).build();
      final words = {
        for (final word in lesson.words)
          word.reviewId: {word.speech, ?word.example?.japanese},
        for (final kana in lesson.kana) kana.reviewId: {kana.character},
        for (final word in lesson.sound?.words ?? const <SoundWord>[])
          word.reviewId: {word.japanese},
        for (final kanji in lesson.kanji)
          kanji.reviewId: {for (final word in kanji.words) word.speech},
        for (final sentence in lesson.sentences)
          sentence.reviewId: {sentence.text.japanese},
      };
      for (final step in steps.whereType<Exercise<Object?>>()) {
        // Changed forms are practised, but not reviewed later.
        if (step is MatchExercise || step.item == null) continue;
        expect(words[step.item], contains(step.spoken), reason: lesson.id);
      }
    }
  });

  test('with romaji off, word explanations use kana only', () {
    for (final lesson in course.lessons.where((l) => l.words.isNotEmpty)) {
      for (var seed = 0; seed < 10; seed++) {
        final steps = LessonBuilder(
          course: course,
          lesson: lesson,
          random: Random(seed),
          canSay: (_) => false,
          showRomaji: false,
        ).build();
        final solutions = [
          for (final step in steps)
            ...switch (step) {
              ChoiceExercise() => [step.solution],
              TypeExercise() => [step.solution],
              TileExercise(kind: ExerciseKind.arrange) => [step.solution],
              _ => const <String>[],
            },
        ].join('\n');
        for (final word in lesson.words) {
          final example = word.example?.romaji;
          if (example != null) expect(solutions, isNot(contains(example)));
          expect(solutions, isNot(contains('read "${word.romaji}"')));
        }
      }
    }
  });
}
