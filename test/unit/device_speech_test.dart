import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/features/audio/data/device_speech_player.dart';

void main() {
  const channel = MethodChannel('flutter_tts');
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late List<String> calls;
  late List<double> rates;
  Completer<int>? talking;

  /// Behaves like Windows: "stop" ends what is being said, and is an error
  /// when nothing ever was.
  setUp(() {
    calls = [];
    rates = [];
    talking = null;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'getLanguages':
          return ['en-US', 'ja-JP'];
        case 'setSpeechRate':
          rates.add(call.arguments as double);
        case 'speak':
          calls.add('speak ${call.arguments}');
          return (talking = Completer()).future;
        case 'stop':
          calls.add('stop');
          expect(talking, isNotNull, reason: 'This would crash on Windows');
          if (!talking!.isCompleted) talking!.complete(1);
      }
      return 1;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<DeviceSpeechPlayer> loaded() async {
    final player = DeviceSpeechPlayer();
    expect((await player.load()).hasDeviceVoice, isTrue);
    return player;
  }

  test('does not stop a voice that is not speaking', () async {
    final player = await loaded();
    await player.stop();
    final first = player.speak('か');
    await pumpEventQueue();
    talking!.complete(1);
    expect(await first, isTrue);
    await player.stop();
    expect(calls, ['speak か']);
  });

  // What flutter_tts 4.2.5 makes of the rate, where 1 is the voice's own speed.
  for (final (platform, speed) in <(TargetPlatform, double Function(double))>[
    (TargetPlatform.windows, (rate) => rate + 0.5),
    (TargetPlatform.android, (rate) => rate * 2),
  ]) {
    test('slow is about half the speed on ${platform.name}', () async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final player = await loaded();
      unawaited(player.speak('か'));
      await pumpEventQueue();
      unawaited(player.speak('か', slowly: true));
      await pumpEventQueue();
      final [normal, slow] = rates.map(speed).toList();
      expect(normal, inInclusiveRange(0.85, 1));
      expect(slow, closeTo(0.5, 0.01));
    });
  }

  test('listening again starts over', () async {
    final player = await loaded();
    final first = player.speak('か');
    await pumpEventQueue();
    unawaited(player.speak('か'));
    expect(await first, isFalse);
    await pumpEventQueue();
    expect(calls, ['speak か', 'stop', 'speak か']);
    expect(talking!.isCompleted, isFalse);
  });

  test('says only the last of several quick requests', () async {
    final player = await loaded();
    final outdated = [player.speak('か'), player.speak('き')];
    unawaited(player.speak('く'));
    await Future.wait(outdated);
    await pumpEventQueue();
    expect(calls, ['speak く']);
  });

  test('stays quiet when stopped before it began', () async {
    final player = await loaded();
    final speech = player.speak('か');
    await player.stop();
    await speech;
    expect(calls, isEmpty);
  });
}
