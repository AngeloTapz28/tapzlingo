import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/data/drift_learner_repository.dart';
import '../domain/speech_player.dart';
import 'asset_sound_effects.dart';
import 'device_speech_player.dart'
    if (dart.library.js_interop) 'browser_speech_player.dart';
import 'recorded_speech_player.dart';

final speechPlayerProvider = Provider<SpeechPlayer>(
  (ref) => RecordedSpeechPlayer(rootBundle, createDeviceSpeech()),
);

/// What this device can say. A slow or broken speech service must never hold
/// up a lesson, so any trouble simply means nothing.
final speechCoverageProvider = FutureProvider<SpeechCoverage>((ref) async {
  try {
    return await ref
        .watch(speechPlayerProvider)
        .load()
        .timeout(const Duration(seconds: 3));
  } on Object {
    return SpeechCoverage.silent;
  }
});

/// The same, but nothing while the learner has the voice switched off.
final activeSpeechProvider = FutureProvider<SpeechCoverage>((ref) async {
  final isOn = await ref.watch(settingsProvider.selectAsync((s) => s.voice));
  final coverage = await ref.watch(speechCoverageProvider.future);
  return isOn ? coverage : SpeechCoverage.silent;
});

final soundEffectsProvider = Provider<SoundEffects>(
  (ref) => AssetSoundEffects(),
);
