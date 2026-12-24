import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart';

import '../domain/speech_player.dart';

SpeechPlayer createDeviceSpeech() => BrowserSpeechPlayer();

/// Uses the Japanese voice a browser offers. flutter_tts is not used here: it
/// ignores "stop" until the voice has started and "speak" until it has
/// stopped, so listening again said a word twice or not at all.
class BrowserSpeechPlayer implements SpeechPlayer {
  // Unlike elsewhere, 1 is the normal speed.
  static const _normalRate = 0.9;
  static const _slowRate = 0.5;

  SpeechSynthesisVoice? _voice;

  /// Completes when the current words have been said, or with false when they
  /// were stopped.
  Completer<bool>? _saying;

  @override
  Future<SpeechCoverage> load() async {
    if (!window.has('speechSynthesis')) return SpeechCoverage.silent;
    var voices = window.speechSynthesis.getVoices().toDart;
    // A browser may list its voices a moment after the page has started.
    for (var i = 0; i < 20 && voices.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      voices = window.speechSynthesis.getVoices().toDart;
    }
    _voice = voices
        .where((voice) => voice.lang.toLowerCase().startsWith('ja'))
        .firstOrNull;
    return SpeechCoverage(hasDeviceVoice: _voice != null);
  }

  @override
  Future<bool> speak(String japanese, {bool slowly = false}) async {
    await stop();
    final voice = _voice;
    if (voice == null) return false;
    final saying = _saying = Completer<bool>();
    // Also called when the browser refuses.
    void finish(Event _) {
      if (!saying.isCompleted) saying.complete(true);
    }

    window.speechSynthesis.speak(
      SpeechSynthesisUtterance(japanese)
        ..voice = voice
        ..lang = voice.lang
        ..rate = slowly ? _slowRate : _normalRate
        ..onend = finish.toJS
        ..onerror = finish.toJS,
    );
    return saying.future;
  }

  @override
  Future<void> stop() async {
    final saying = _saying;
    if (saying == null) return;
    _saying = null;
    if (!saying.isCompleted) {
      saying.complete(false);
      window.speechSynthesis.cancel();
    }
  }
}
