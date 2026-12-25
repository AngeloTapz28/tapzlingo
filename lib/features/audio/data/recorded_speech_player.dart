import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/speech_player.dart';

const _folder = 'assets/audio/recordings';

/// Reads the list of recordings, refusing any without a full credit.
Future<Map<String, Recording>> loadRecordings(AssetBundle bundle) async {
  // Not read as text, which stalls in widget tests for a file this long.
  final data = await bundle.load('$_folder/recordings.json');
  final json = jsonDecode(
    utf8.decode(Uint8List.sublistView(data)),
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

/// Credits for the licence page, together for each speaker and source.
Stream<LicenseEntry> recordingLicenses(AssetBundle bundle) async* {
  final credits = <(String, String), Map<String, List<String>>>{};
  for (final recording in (await loadRecordings(bundle)).values) {
    credits
        .putIfAbsent((recording.speaker, recording.license), () => {})
        .putIfAbsent(recording.source, () => [])
        .add(recording.text);
  }
  for (final MapEntry(key: (speaker, license), value: sources)
      in credits.entries) {
    yield LicenseEntryWithLineBreaks(
      const ['Japanese recordings'],
      [
        'Speaker: $speaker',
        'License: $license',
        for (final MapEntry(key: source, value: texts) in sources.entries)
          '${texts.join('、')}\nSource: $source',
      ].join('\n\n'),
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
      await player.setSource(AssetSource('audio/recordings/${recording.file}'));
      if (request != _request) return false;
      // After the source, because Windows goes back to full speed for a new one.
      await player.setPlaybackRate(slowly ? 0.65 : 1);
      // Stopping also changes the state, so this never waits forever.
      final ended = player.onPlayerStateChanged.firstWhere(
        (state) =>
            state == PlayerState.completed || state == PlayerState.stopped,
      );
      await player.resume();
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
