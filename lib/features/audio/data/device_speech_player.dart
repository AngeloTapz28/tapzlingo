import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../domain/speech_player.dart';

/// Uses the Japanese voice built into the operating system. It is synthetic,
/// not a recording of a person.
class DeviceSpeechPlayer implements SpeechPlayer {
  // Half is the normal speed on every platform.
  static const _normalRate = 0.45;
  static const _slowRate = 0.25;

  FlutterTts? _engine;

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
  Future<void> speak(String japanese, {bool slowly = false}) async {
    try {
      await _engine?.stop();
      await _engine?.setSpeechRate(slowly ? _slowRate : _normalRate);
      await _engine?.speak(japanese);
    } on PlatformException {
      // Learners can always skip listening questions, so stay quiet.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _engine?.stop();
    } on PlatformException {
      // Nothing was playing.
    }
  }
}
