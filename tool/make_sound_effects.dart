// Creates the short sounds in assets/audio/effects from plain sine tones, so
// they are the project's own and need no licence. Run after changing a tune:
//   dart run tool/make_sound_effects.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const _rate = 44100;

/// Notes as (start in seconds, length in seconds, pitch in hertz).
const _tunes = {
  'correct': [(0.0, 0.16, 659.25), (0.09, 0.30, 987.77)],
  'wrong': [(0.0, 0.16, 311.13), (0.12, 0.28, 261.63)],
  'finish': [
    (0.0, 0.20, 523.25), (0.12, 0.20, 659.25), //
    (0.24, 0.20, 783.99), (0.36, 0.60, 1046.50),
  ],
};

void main() {
  _tunes.forEach((name, notes) {
    final seconds = notes.map((n) => n.$1 + n.$2).reduce(max);
    final samples = List.filled((seconds * _rate).ceil(), 0.0);
    for (final (start, length, pitch) in notes) {
      final first = (start * _rate).round();
      for (var i = 0; i < length * _rate && first + i < samples.length; i++) {
        final t = i / _rate;
        // A quick rise and a slow fade avoid clicks and sound like a chime.
        final volume = min(1, t / 0.008) * pow(1 - t / length, 2);
        samples[first + i] +=
            volume * (sin(2 * pi * pitch * t) + 0.25 * sin(4 * pi * pitch * t));
      }
    }
    File('assets/audio/effects/$name.wav').writeAsBytesSync(_wav(samples));
  });
}

Uint8List _wav(List<double> samples) {
  final loudest = samples.map((s) => s.abs()).reduce(max);
  final bytes = ByteData(44 + samples.length * 2);
  void text(int at, String value) {
    for (var i = 0; i < value.length; i++) {
      bytes.setUint8(at + i, value.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  bytes.setUint32(4, 36 + samples.length * 2, Endian.little);
  text(8, 'WAVEfmt ');
  bytes
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, _rate, Endian.little)
    ..setUint32(28, _rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  bytes.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final value = (samples[i] / loudest * 0.5 * 32767).round();
    bytes.setInt16(44 + i * 2, value, Endian.little);
  }
  return bytes.buffer.asUint8List();
}
