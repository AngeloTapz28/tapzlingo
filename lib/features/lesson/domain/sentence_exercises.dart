import 'dart:math';

import '../../learn/domain/course.dart';
import 'exercise.dart';
import 'sentence_order.dart';

/// Exercises on a whole sentence, shared by word and grammar lessons.
class SentenceExercises {
  const SentenceExercises({required this.random, required this.showRomaji});

  final Random random;
  final bool showRomaji;

  String solutionFor(Example sentence) => switch (sentence) {
    _ when showRomaji => '${sentence.japanese} (${sentence.romaji})',
    _ when sentence.needsReading =>
      '${sentence.japanese} (${sentence.reading})',
    _ => sentence.japanese,
  };

  static bool canArrange(Example sentence) =>
      japaneseTiles(sentence.reading).length >= 3;

  static bool canTranslate(Example sentence) =>
      englishTiles(sentence.english).length >= 3;

  TileExercise arrange(Example sentence, {required String item}) {
    final model = japaneseTiles(sentence.reading);
    return TileExercise(
      ExerciseKind.arrange,
      item: item,
      spoken: sentence.japanese,
      prompt: sentence.english,
      tilesSpeak: true,
      tiles: _scrambled(model, (tiles) => isValidJapaneseOrder(tiles, model)),
      accepted: (tiles) => isValidJapaneseOrder(tiles, model),
      solution: showRomaji
          ? '${sentence.reading} (${sentence.romaji})'
          : sentence.reading,
      tip: (tiles) => japaneseOrderTip(tiles, model),
    );
  }

  /// [others] are sentences from the same lesson, which lend spare tiles.
  TileExercise translate(
    Example sentence, {
    required String item,
    required Iterable<Example> others,
  }) {
    final model = englishTiles(sentence.english);
    final used = {for (final word in model) word.toLowerCase()};
    // Longer words only, so that spare tiles cannot slip into a second
    // correct answer the way "the" could.
    final spare = {
      for (final other in others)
        for (final tile in englishTiles(other.english))
          if (tile.length >= 4 && !used.contains(tile.toLowerCase())) tile,
    }.toList()..shuffle(random);
    return TileExercise(
      ExerciseKind.translate,
      item: item,
      spoken: sentence.japanese,
      prompt: sentence.japanese,
      promptSpeech: sentence.japanese,
      hint: sentence.needsReading ? sentence.reading : null,
      tiles: _scrambled([
        ...model,
        ...spare.take(2),
      ], (tiles) => isValidEnglishOrder(tiles, model)),
      accepted: (tiles) => isValidEnglishOrder(tiles, model),
      solution: sentence.english,
    );
  }

  /// Shuffled, but never into an order that already answers the question.
  List<String> _scrambled(
    List<String> tiles,
    bool Function(List<String>) isSolved,
  ) {
    for (var attempt = 0; attempt < 20; attempt++) {
      final order = [...tiles]..shuffle(random);
      if (!isSolved(order)) return order;
    }
    return tiles.reversed.toList();
  }
}
