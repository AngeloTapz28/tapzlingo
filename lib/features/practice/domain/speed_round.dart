import 'dart:math';

import '../../learn/domain/course.dart';
import 'practice_book.dart';

/// A learned character or word, as the speed round asks it.
class SpeedItem {
  SpeedItem._({
    required this.japanese,
    required this.speech,
    required this.meaning,
    required this.isCharacter,
    required Iterable<String> senses,
    this.reading,
  }) : _senses = senses.toSet();

  /// Null for sentences, which take too long to read.
  static SpeedItem? of(PracticeEntry entry) {
    SpeedItem word(String japanese, String english, [String? reading]) =>
        SpeedItem._(
          japanese: japanese,
          speech: entry.speech,
          meaning: _capitalised(LearnedItem.shortened(english)),
          reading: reading,
          isCharacter: false,
          senses: _words.allMatches(english.toLowerCase()).map((m) => m[0]!),
        );
    if (entry.kana case final kana?) {
      return SpeedItem._(
        japanese: kana.character,
        speech: entry.speech,
        meaning: kana.romaji,
        isCharacter: true,
        // を is "o (wo)", and sounds like お.
        senses: [kana.romaji.split(' ').first],
      );
    }
    if (entry.word case final it?) {
      return word(it.japanese, it.english, it.needsReading ? it.reading : null);
    }
    if (entry.sound case final it?) return word(it.japanese, it.english);
    if (entry.kanji case final it?) return word(it.character, it.meaning);
    return null;
  }

  static final _words = RegExp("[a-z']+");

  /// Kanji meanings are written small, which would give them away.
  static String _capitalised(String text) =>
      text.split(',').first.replaceRange(0, 1, text[0].toUpperCase());

  final String japanese;
  final String speech;
  final String meaning;
  final String? reading;

  /// Characters are asked by their sound, everything else by its meaning.
  final bool isCharacter;
  final Set<String> _senses;

  /// Whether both can be offered without two answers being right. "Thousand"
  /// and "one thousand" cannot, nor can two words for mother.
  bool _fitsWith(SpeedItem other) =>
      isCharacter == other.isCharacter &&
      japanese != other.japanese &&
      !_senses.any(other._senses.contains);
}

class SpeedQuestion {
  const SpeedQuestion({required this.item, required this.choices});

  final SpeedItem item;
  final List<SpeedItem> choices;

  int get answer => choices.indexOf(item);
}

/// The endless questions of a speed round. Everything learned comes by once
/// before anything returns.
class SpeedDeck {
  SpeedDeck(PracticeBook book, this._random)
    : _items = [for (final entry in book.entries) ?SpeedItem.of(entry)];

  static const roundLength = Duration(seconds: 60);
  static const choiceCount = 4;

  final Random _random;
  final List<SpeedItem> _items;
  final _waiting = <SpeedItem>[];

  /// Whether enough has been learned for a question with four answers.
  bool get canPlay => _items.any((item) => _question(item) != null);

  /// Only when [canPlay].
  SpeedQuestion next() {
    while (true) {
      if (_waiting.isEmpty) _waiting.addAll([..._items]..shuffle(_random));
      final question = _question(_waiting.removeLast());
      if (question != null) return question;
    }
  }

  SpeedQuestion? _question(SpeedItem item) {
    final choices = [item];
    for (final other in [..._items]..shuffle(_random)) {
      if (!choices.every(other._fitsWith)) continue;
      choices.add(other);
      if (choices.length == choiceCount) {
        return SpeedQuestion(item: item, choices: choices..shuffle(_random));
      }
    }
    return null;
  }
}

/// How a finished round went.
class SpeedResult {
  const SpeedResult({required this.right, required this.missed});

  final int right;

  /// Each item once, in the order they were missed.
  final List<SpeedItem> missed;

  /// The same as other practice, so that a minute here is worth no more.
  /// Nothing without a single right answer.
  int get xp => min(5, (right / 2).ceil());
}
