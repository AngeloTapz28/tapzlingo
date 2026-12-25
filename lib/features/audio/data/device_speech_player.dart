import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../domain/speech_player.dart';

SpeechPlayer createDeviceSpeech() => DeviceSpeechPlayer();

/// Uses the Japanese voice built into the operating system. It is synthetic,
/// not a recording of a person. Browsers use `browser_speech_player.dart`.
class DeviceSpeechPlayer implements SpeechPlayer {
  // Half is the normal speed on every platform but the web.
  static const _normalRate = 0.45;
  static const _slowRate = 0.25;

  /// On Windows, flutter_tts adds a half to the rate, so this is half speed.
  static const _slowRateOnWindows = 0.0;

  static double get _slow => defaultTargetPlatform == TargetPlatform.windows
      ? _slowRateOnWindows
      : _slowRate;

  FlutterTts? _engine;

  /// Goes up with every request, so that an older one knows it is outdated.
  int _request = 0;
  bool _isSpeaking = false;

  @override
  Future<SpeechCoverage> load() async {
    try {
      final engine = _engine ??= FlutterTts();
      final languages = await engine.getLanguages as List<Object?>?;
      final japanese = languages
          ?.map((language) => '$language')
          .where((language) => language.toLowerCase().startsWith('ja'))
          .firstOrNull;
      if (japanese == null) return SpeechCoverage.silent;
      await engine.setLanguage(japanese);
      await engine.awaitSpeakCompletion(true);
      return const SpeechCoverage(hasDeviceVoice: true);
    } on MissingPluginException {
      return SpeechCoverage.silent; // No speech on this platform, as on Linux.
    } on PlatformException {
      return SpeechCoverage.silent;
    }
  }

  @override
  Future<bool> speak(String japanese, {bool slowly = false}) async {
    final request = ++_request;
    try {
      await _silence();
      if (request != _request) return false;
      await _engine?.setSpeechRate(slowly ? _slow : _normalRate);
      if (request != _request) return false;
      _isSpeaking = true;
      await _engine?.speak(japanese);
    } on PlatformException {
      // Learners can always skip listening questions, so stay quiet.
    } finally {
      if (request == _request) _isSpeaking = false;
    }
    return request == _request;
  }

  @override
  Future<void> stop() async {
    _request++;
    try {
      await _silence();
    } on PlatformException {
      // Nothing was playing.
    }
  }

  /// Only stops what is being said: on Windows, flutter_tts 4.2.5 uses a
  /// result that does not exist when it is told to stop before it ever spoke.
  Future<void> _silence() async {
    if (!_isSpeaking) return;
    _isSpeaking = false;
    await _engine?.stop();
  }
}
