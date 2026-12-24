@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/features/audio/data/browser_speech_player.dart';
import 'package:web/web.dart';

/// Run with `flutter test --platform chrome test/browser`.
void main() {
  late List<String> calls;
  late List<JSObject> queue;
  late int asked;

  void fire(JSObject utterance, String handler) => utterance
      .getProperty<JSFunction>(handler.toJS)
      .callAsFunction(utterance, Event('x'));

  /// Stands in for the browser's voice, which lists [voices] on request number
  /// [late].
  void install({List<String> voices = const ['en-US', 'ja-JP'], int late = 0}) {
    final fake = JSObject()
      ..['getVoices'] = (() => [
        if (asked++ >= late)
          for (final lang in voices) JSObject()..['lang'] = lang.toJS,
      ].toJS).toJS
      ..['speak'] = ((JSObject it) {
        final text = it.getProperty<JSString>('text'.toJS).toDart;
        final rate = it.getProperty<JSNumber>('rate'.toJS).toDartDouble;
        calls.add('$text ${rate.toStringAsFixed(1)}');
        queue.add(it);
      }).toJS
      ..['cancel'] = (() {
        calls.add('cancel');
        final stopped = queue;
        queue = [];
        // Browsers report this later, when the next words are waiting.
        for (final it in stopped) {
          Timer.run(() => fire(it, 'onerror'));
        }
      }).toJS;
    // The real utterance refuses a pretend voice.
    globalContext['SpeechSynthesisUtterance'] = ((
      JSString text,
    ) => JSObject()..['text'] = text).toJS;
    globalContext
        .getProperty<JSObject>('Object'.toJS)
        .callMethod<JSAny?>(
          'defineProperty'.toJS,
          window,
          'speechSynthesis'.toJS,
          JSObject()
            ..['value'] = fake
            ..['configurable'] = true.toJS,
        );
  }

  setUp(() {
    calls = [];
    queue = [];
    asked = 0;
  });

  test('waits for a browser that lists its voices late', () async {
    install(late: 3);
    expect((await BrowserSpeechPlayer().load()).hasDeviceVoice, isTrue);
  });

  test('gives up in time when there is no voice at all', () async {
    install(voices: []);
    final clock = Stopwatch()..start();
    expect((await BrowserSpeechPlayer().load()).hasDeviceVoice, isFalse);
    // Lessons wait three seconds at most.
    expect(clock.elapsed, lessThan(const Duration(seconds: 3)));
  });

  test('does not wait when none of the voices is Japanese', () async {
    install(voices: ['en-US']);
    expect((await BrowserSpeechPlayer().load()).hasDeviceVoice, isFalse);
    expect(asked, 1);
  });

  test('listening again starts over, also before the voice began', () async {
    install();
    final player = BrowserSpeechPlayer();
    await player.load();
    final first = player.speak('か');
    await pumpEventQueue();
    var isDone = false;
    final second = player.speak('か')..then((_) => isDone = true).ignore();
    expect(await first, isFalse);
    await pumpEventQueue();
    expect(calls, ['か 0.9', 'cancel', 'か 0.9']);
    // The late news about the first must not end the second.
    expect(isDone, isFalse);
    fire(queue.single, 'onend');
    expect(await second, isTrue);
  });

  test('stops once, and only while speaking', () async {
    install();
    final player = BrowserSpeechPlayer();
    await player.load();
    await player.stop();
    final speech = player.speak('か', slowly: true);
    await pumpEventQueue();
    await player.stop();
    await player.stop();
    await speech;
    expect(calls, ['か 0.5', 'cancel']);
  });
}
