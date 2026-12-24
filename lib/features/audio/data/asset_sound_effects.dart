import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import '../domain/speech_player.dart';

class AssetSoundEffects implements SoundEffects {
  AudioPlayer? _player;

  @override
  void play(SoundEffect effect) => unawaited(_play(effect));

  Future<void> _play(SoundEffect effect) async {
    try {
      final player = _player ??= await _open();
      await player.stop();
      await player.play(AssetSource('audio/effects/${effect.name}.wav'));
    } on Exception {
      // A missing chime must never get in the way of an answer.
    }
  }

  static Future<AudioPlayer> _open() async {
    final player = AudioPlayer(playerId: 'effects');
    await player.setAudioContext(
      AudioContextConfig(
        // Chimes play over the learner's music, and stay quiet on a silenced
        // phone.
        focus: AudioContextConfigFocus.mixWithOthers,
        respectSilence: true,
      ).build(),
    );
    return player;
  }
}
