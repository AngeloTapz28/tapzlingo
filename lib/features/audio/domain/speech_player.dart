/// One recording of a person, with the credit its licence asks for.
class Recording {
  const Recording({
    required this.text,
    required this.file,
    required this.speaker,
    required this.source,
    required this.license,
  });

  final String text;
  final String file;
  final String speaker;
  final String source;
  final String license;
}

/// What can be said aloud on this device.
class SpeechCoverage {
  const SpeechCoverage({
    this.hasDeviceVoice = false,
    this.recordings = const {},
  });

  /// Nothing: no voice and no recordings, or the learner turned them off.
  static const silent = SpeechCoverage();

  /// Whether the device has its own, synthetic, Japanese voice.
  final bool hasDeviceVoice;

  /// Recordings by the text they say.
  final Map<String, Recording> recordings;

  bool canSay(String japanese) =>
      hasDeviceVoice || recordings.containsKey(japanese);

  /// Tells learners whether they hear a person or a machine.
  String describe(String japanese) => switch (recordings[japanese]) {
    final recording? => 'Recorded by ${recording.speaker}',
    null => 'Your device\'s computer voice',
  };
}

/// Says Japanese aloud. The rest of the app only knows this interface.
abstract interface class SpeechPlayer {
  Future<SpeechCoverage> load();

  /// Stops anything already playing, then says [japanese]. Done when it has
  /// been said, or was stopped: then the answer is false.
  Future<bool> speak(String japanese, {bool slowly = false});

  Future<void> stop();
}

enum SoundEffect { correct, wrong, finish }

abstract interface class SoundEffects {
  void play(SoundEffect effect);
}
