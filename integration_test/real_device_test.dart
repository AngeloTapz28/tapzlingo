import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:tapzlingo/app/app.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/audio/data/device_speech_player.dart';
import 'package:tapzlingo/features/audio/domain/speech_player.dart';
import 'package:tapzlingo/features/reminders/data/local_reminder_scheduler.dart';
import 'package:tapzlingo/features/reminders/data/reminder_providers.dart';

import '../test/support/harness.dart' show FakeReminders;
import '../test/support/lesson_robot.dart';

/// Keeps the test away from a learner's real data.
class _TestFolders extends PathProviderPlatform {
  _TestFolders(this.folder);

  final String folder;

  @override
  Future<String?> getApplicationSupportPath() async => folder;

  @override
  Future<String?> getTemporaryPath() async => folder;
}

/// Runs on a real device with its real database, sound and notifications:
///   flutter test integration_test -d windows
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;

  setUpAll(() async {
    folder = await Directory.systemTemp.createTemp('tapzlingo_device');
    PathProviderPlatform.instance = _TestFolders(folder.path);
  });

  Future<void> start(WidgetTester tester) async {
    final clock = Stopwatch()..start();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        retry: (_, _) => null,
        overrides: [
          reminderSchedulerProvider.overrideWithValue(FakeReminders()),
        ],
        child: const TapzlingoApp(),
      ),
    );
    final home = find.textContaining(RegExp('^(Start|Continue) learning'));
    while (home.evaluate().isEmpty) {
      if (clock.elapsed > const Duration(seconds: 20)) fail('Never started');
      await tester.pump(const Duration(milliseconds: 20));
    }
    debugPrint('MEASURED home after ${clock.elapsedMilliseconds} ms');
  }

  testWidgets('a lesson is played, saved, and still there after a restart', (
    tester,
  ) async {
    await start(tester);
    final robot = LessonRobot(tester);
    await robot.open('hira-a');
    await robot.playToEnd();
    expect(find.text('Perfect lesson!'), findsOneWidget);

    // Closing the scope closes the database, as closing the app does.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await start(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1-day streak'), findsOneWidget);
    expect(find.text('0 / 20 XP'), findsNothing);
    final names = folder.listSync().map((f) => f.uri.pathSegments.last);
    expect(names, contains('$databaseName.sqlite'));
    expect(names, contains('$databaseName-backup.sqlite'));
  });

  testWidgets('every sound effect really plays', (tester) async {
    for (final effect in SoundEffect.values) {
      final player = AudioPlayer();
      final done = player.onPlayerComplete.first;
      await player.play(AssetSource('audio/effects/${effect.name}.wav'));
      await done.timeout(const Duration(seconds: 5));
      await player.dispose();
    }
  });

  testWidgets('the device voice answers, whether or not it is Japanese', (
    tester,
  ) async {
    final speech = DeviceSpeechPlayer();
    final coverage = await speech.load();
    debugPrint('MEASURED Japanese voice: ${coverage.hasDeviceVoice}');
    if (coverage.hasDeviceVoice) {
      await speech.speak('こんにちは');
      await speech.stop();
    }
  });

  testWidgets('reminders are handed to the system and taken back', (
    tester,
  ) async {
    final scheduler = LocalReminderScheduler(windowsId: 'Tapzlingo.Test');
    if (!scheduler.isSupported) return;
    final now = DateTime.now();
    await scheduler.replaceAll([
      for (var day = 2; day < 5; day++) now.add(Duration(days: day)),
    ]);
    expect(await scheduler.pendingCount(), 3);
    await scheduler.replaceAll([now.add(const Duration(days: 2))]);
    expect(await scheduler.pendingCount(), 1);
    await scheduler.replaceAll(const []);
    expect(await scheduler.pendingCount(), 0);
  });
}
