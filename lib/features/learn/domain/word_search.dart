import 'course.dart';

/// Finds words by Japanese, reading, romaji or English.
///
/// Spaces and capitals are ignored, so "ohayougozaimasu" and
/// "Ohayou gozaimasu" both work.
List<Word> searchWords(Iterable<Word> words, String query) {
  final wanted = _plain(query);
  if (wanted.isEmpty) return words.toList();
  return [
    for (final word in words)
      if ([
        word.japanese,
        word.reading,
        word.romaji,
        word.english,
      ].any((field) => _plain(field).contains(wanted)))
        word,
  ];
}

String _plain(String text) =>
    text.toLowerCase().replaceAll(RegExp(r"[\s'’]"), '');
