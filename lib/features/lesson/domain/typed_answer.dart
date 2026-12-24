/// Compares typed readings fairly.
///
/// Learners may type kana or romaji, in any common spelling: "shi" or "si",
/// "ō" or "ou". Long and short vowels still differ, because they make
/// different words in Japanese.
bool sameReading(String typed, String expected) {
  final answer = _canonical(typed);
  return answer.isNotEmpty && answer == _canonical(expected);
}

String _canonical(String text) {
  var s = text.toLowerCase().replaceAll(RegExp(r"[\s'’\-.,?!、。]"), '');
  // Katakana to hiragana, so either script is accepted.
  s = String.fromCharCodes([
    for (final code in s.codeUnits)
      code >= 0x30A1 && code <= 0x30F6 ? code - 0x60 : code,
  ]);
  const spellings = {
    'ā': 'aa', 'ī': 'ii', 'ū': 'uu', 'ē': 'ee', 'ō': 'ou', //
    'â': 'aa', 'î': 'ii', 'û': 'uu', 'ê': 'ee', 'ô': 'ou',
    'oo': 'ou',
    'tch': 'cch',
    'shi': 'si', 'sh': 'sy',
    'chi': 'ti', 'cch': 'tty', 'ch': 'ty',
    'tsu': 'tu', 'fu': 'hu',
    'ji': 'zi', 'jy': 'zy', 'j': 'zy',
  };
  spellings.forEach((from, to) => s = s.replaceAll(from, to));
  // "shimbun" and "shinbun" are both in use.
  return s.replaceAll(RegExp('m(?=[bp])'), 'n').replaceAll('ttyi', 'tti');
}
