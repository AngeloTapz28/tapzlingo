import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/app/app.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/database/database_files.dart';
import 'package:tapzlingo/core/utils/clock.dart';
import 'package:tapzlingo/features/audio/data/audio_providers.dart';
import 'package:tapzlingo/features/audio/domain/speech_player.dart';
import 'package:tapzlingo/features/gamification/data/drift_progress_repository.dart';
import 'package:tapzlingo/features/learn/data/drift_curriculum_repository.dart';
import 'package:tapzlingo/features/lesson/application/lesson_player.dart';
import 'package:tapzlingo/features/profile/data/drift_learner_repository.dart';
import 'package:tapzlingo/features/reminders/data/reminder_providers.dart';
import 'package:tapzlingo/features/reminders/domain/reminders.dart';
import 'package:tapzlingo/features/writing/domain/stroke.dart';

/// A fixed Wednesday morning.
final testNow = DateTime(2026, 6, 17, 9);

AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

DriftProgressRepository progressAt(AppDatabase db, DateTime time) =>
    DriftProgressRepository(db, () => time);

/// The real stroke data, read straight from the file.
final Map<String, List<Stroke>> strokeBook = {
  for (final MapEntry(:key, :value)
      in ((jsonDecode(File('assets/content/strokes.json').readAsStringSync())
                  as Map<String, dynamic>)['strokes']
              as Map<String, dynamic>)
          .entries)
    key: [
      for (final text in (value as List).cast<String>()) Stroke.parse(text),
    ],
};

/// Records what would have been said aloud.
class FakeSpeech implements SpeechPlayer {
  FakeSpeech({this.available = false});

  final bool available;
  final spoken = <String>[];
  final slow = <String>[];

  /// Set to keep each sentence going until it is completed.
  Completer<void>? saying;
  int stops = 0;
  int _request = 0;

  @override
  Future<SpeechCoverage> load() async =>
      SpeechCoverage(hasDeviceVoice: available);

  @override
  Future<bool> speak(String japanese, {bool slowly = false}) async {
    final request = ++_request;
    spoken.add(japanese);
    if (slowly) slow.add(japanese);
    await saying?.future;
    return request == _request;
  }

  @override
  Future<void> stop() async {
    stops++;
    _request++;
  }
}

class FakeSoundEffects implements SoundEffects {
  final played = <SoundEffect>[];

  @override
  void play(SoundEffect effect) => played.add(effect);
}

class FakeReminders implements ReminderScheduler {
  FakeReminders({this.isSupported = true, this.allow = true});

  @override
  final bool isSupported;
  final bool allow;
  bool failing = false;

  /// What is scheduled now.
  List<DateTime> times = const [];

  @override
  Future<bool> requestPermission() async => allow;

  @override
  Future<void> replaceAll(List<DateTime> times) async {
    if (failing) throw StateError('no notifications');
    this.times = times;
  }
}

/// Imports the real curriculum and creates the learner.
Future<void> seed(AppDatabase db) async {
  rootBundle.clear();
  await DriftCurriculumRepository(
    db,
    rootBundle,
    () => testNow,
  ).syncBundledContent();
  await DriftLearnerRepository(db, () => testNow).ensureProfile();
}

/// Four days of realistic progress, ending today.
Future<void> seedProgress(AppDatabase db) async {
  const lessons = ['hira-a', 'hira-ka', 'hira-sa'];
  await progressAt(
    db,
    testNow.subtract(const Duration(days: 3)),
  ).recordLessonCompletion(lessonId: lessons[0], xp: 10, accuracy: 1);
  await progressAt(
    db,
    testNow.subtract(const Duration(days: 2)),
  ).recordLessonCompletion(lessonId: lessons[0], xp: 10, accuracy: 0.8);
  await progressAt(
    db,
    testNow.subtract(const Duration(days: 1)),
  ).recordLessonCompletion(lessonId: lessons[1], xp: 10, accuracy: 0.9);
  await progressAt(
    db,
    testNow,
  ).recordLessonCompletion(lessonId: lessons[2], xp: 10, accuracy: 1);
}

Future<void> pumpApp(
  WidgetTester tester,
  AppDatabase db, {
  Size size = const Size(1440, 900),
  FakeSpeech? speech,
  FakeSoundEffects? sounds,
  FakeReminders? reminders,
  Clock? clock,
  DatabaseFiles? files,
  AppDatabase Function()? reopen,
  List<Override> overrides = const [],
}) async {
  // The bundle caches futures from the previous test's fake clock, and those
  // never complete in this one.
  rootBundle.clear();
  var opened = false;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Not awaited: after a failed test the app is still on screen, and waiting
  // for its database to close would hang every test that follows.
  addTearDown(() => unawaited(db.close()));
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWith((_) {
          final database = opened ? reopen?.call() ?? db : db;
          opened = true;
          return database;
        }),
        databaseFilesProvider.overrideWithValue(files),
        clockProvider.overrideWithValue(clock ?? () => testNow),
        speechPlayerProvider.overrideWithValue(speech ?? FakeSpeech()),
        soundEffectsProvider.overrideWithValue(sounds ?? FakeSoundEffects()),
        reminderSchedulerProvider.overrideWithValue(
          reminders ?? FakeReminders(),
        ),
        randomProvider.overrideWithValue(Random(7)),
        ...overrides,
      ],
      child: const TapzlingoApp(),
    ),
  );
  await settle(tester);
}

/// Pumps a fixed time: the loading skeleton pulses forever, so
/// pumpAndSettle would hang if a page were still loading.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}
