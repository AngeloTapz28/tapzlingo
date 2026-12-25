/// Word order rules for sentence exercises.
///
/// Japanese phrases can move freely as long as each keeps its particle and
/// the verb stays last. Marking a valid order wrong would teach something
/// false, so every such order is accepted.
library;

const _particles = {
  'は', 'が', 'を', 'に', 'へ', 'で', 'と', 'から', 'まで', //
};

/// Words that stand alone and can also move, like "every morning".
const _freeWords = {
  'まいあさ', 'まいにち', 'きのう', 'あした', //
  'ふたつ', 'みっつ', 'にひき', 'いちまい', 'いっしょに', //
  'ごふん', 'さんじゅっぷん', 'いちじかん',
};

/// Splits a spaced reading into movable phrases and the fixed ending.
({List<String> opening, List<List<String>> phrases, List<String> ending})
_parse(List<String> tokens) {
  final opening = <String>[];
  final phrases = <List<String>>[];
  var current = <String>[];
  for (final (index, token) in tokens.indexed) {
    current.add(token);
    final next = index + 1 < tokens.length ? tokens[index + 1] : null;
    if (token.endsWith('、')) {
      opening.addAll(current);
      current = [];
    } else if (_particles.contains(token) && current.length > 1 ||
        // "Yesterday" with a particle is an ordinary phrase.
        _freeWords.contains(token) &&
            current.length == 1 &&
            !_particles.contains(next)) {
      phrases.add(current);
      current = [];
    }
  }
  return (opening: opening, phrases: phrases, ending: current);
}

bool isValidJapaneseOrder(List<String> answer, List<String> model) {
  if (answer.length != model.length) return false;
  final parts = _parse(model);
  var rest = [...answer];

  bool takeFront(List<String> wanted) {
    if (rest.length < wanted.length) return false;
    for (var i = 0; i < wanted.length; i++) {
      if (rest[i] != wanted[i]) return false;
    }
    rest = rest.sublist(wanted.length);
    return true;
  }

  if (!takeFront(parts.opening)) return false;
  final waiting = [...parts.phrases];
  while (waiting.isNotEmpty) {
    final next = waiting.indexWhere(takeFront);
    if (next < 0) return false;
    waiting.removeAt(next);
  }
  return takeFront(parts.ending) && rest.isEmpty;
}

String? japaneseOrderTip(List<String> answer, List<String> model) {
  if (answer.isEmpty) return null;
  if (answer.last != model.last) {
    return 'Japanese sentences end with the verb or です.';
  }
  if (_particles.contains(answer.first)) {
    return 'Small words like は and を come after the word they belong to.';
  }
  return null;
}

/// "I drink coffee every morning" may also start with "every morning".
bool isValidEnglishOrder(List<String> answer, List<String> model) {
  if (_same(answer, model)) return true;
  const canLead = {
    'in', 'on', 'at', 'by', 'to', 'with', 'every', 'please', 'mom', //
    'yesterday', 'today', 'tomorrow', 'now', 'for', 'from',
  };
  for (var cut = 1; cut < model.length; cut++) {
    final tail = model.sublist(cut);
    final movedForward = canLead.contains(tail.first);
    final movedBack = cut == 1 && model.first == 'please';
    if ((movedForward || movedBack) &&
        _same(answer, [...tail, ...model.sublist(0, cut)])) {
      return true;
    }
  }
  return false;
}

bool _same(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Lower-case words without punctuation, keeping "I" as it is.
List<String> englishTiles(String sentence) => [
  for (final (index, word)
      in sentence.replaceAll(RegExp('[.,?!]'), '').split(' ').indexed)
    index == 0 && !RegExp(r"^I('|$)").hasMatch(word)
        ? word.toLowerCase()
        : word == 'Mom'
        ? 'mom'
        : word,
];

/// How a word from a sentence is said on its own. A voice cannot tell that は
/// is the particle, and would say "ha".
String saidAlone(String tile) => switch (tile) {
  'は' => 'わ',
  'へ' => 'え',
  'を' => 'お',
  _ => tile,
};

List<String> japaneseTiles(String reading) =>
    reading.replaceAll('。', '').split(' ');
