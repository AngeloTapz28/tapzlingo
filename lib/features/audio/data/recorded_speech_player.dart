import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/speech_player.dart';

const _folder = 'assets/audio/recordings';

/// Reads the list of recordings, refusing any without a full credit.
Future<Map<String, Recording>> loadRecordings(AssetBundle bundle) async {
  final json = jsonDecode(
    await bundle.loadString('$_folder/recordings.json'),
  ) as Map<String, dynamic>;
  final recordings = <String, Recording>{};
  for (final entry
      in (json['recordings'] as List).cast<Map<String, dynamic>>()) {
    String field(String name) {
      final value = entry[name];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('A recording has no "$name": $entry');
      }
      return value;
    }

    final recording = Recording(
      text: field('text'),
      file: field('file'),
      speaker: field('speaker'),
      source: field('source'),
      license: field('license'),
    );
    recordings[recording.text] = recording;
  }
  return recordings;
}

/// Credits for the licence page.
Stream<LicenseEntry> recordingLicenses(AssetBundle bundle) async* {
  for (final recording in (await loadRecordings(bundle)).values) {
    yield LicenseEntryWithLineBreaks(
      const ['Japanese recordings'],
      '${recording.text}\nSpeaker: ${recording.speaker}\n'
      'Source: ${recording.source}\nLicense: ${recording.license}',
    );
  }
}

/// Plays a recording of a person when there is one, and otherwise hands over
/// to [_fallback].
class RecordedSpeechPlayer implements SpeechPlayer {
  RecordedSpeechPlayer(this._bundle, this._fallback, {this._player});

  final AssetBundle _bundle;
  final SpeechPlayer _fallback;
  AudioPlayer? _player;
  Map<String, Recording> _recordings = const {};

  /// Goes up with every request, so that an older one knows it is outdated.
  int _request = 0;

  @override
  Future<SpeechCoverage> load() async {
    _recordings = await loadRecordings(_bundle);
    final device = await _fallback.load();
    return SpeechCoverage(
      hasDeviceVoice: device.hasDeviceVoice,
      recordings: _recordings,
    );
  }

  @override
  Future<bool> speak(String japanese, {bool slowly = false}) async {
    final request = ++_request;
    await _silence();
    if (request != _request) return false;
    final recording = _recordings[japanese];
    if (recording == null) {
      return _fallback.speak(japanese, slowly: slowly);
    }
    final player = _player ??= AudioPlayer(playerId: 'speech');
    try {
      await player.setPlaybackRate(slowly ? 0.65 : 1);
      // Stopping also changes the state, so this never waits forever.
      final ended = player.onPlayerStateChanged.firstWhere(
        (state) =>
            state == PlayerState.completed || state == PlayerState.stopped,
      );
      await player.play(AssetSource('audio/recordings/${recording.file}'));
      await ended;
    } on Exception {
      if (request != _request) return false;
      return _fallback.speak(japanese, slowly: slowly);
    }
    return request == _request;
  }

  @override
  Future<void> stop() {
    _request++;
    return _silence();
  }

  Future<void> _silence() async {
    await _player?.stop();
    await _fallback.stop();
  }
}
