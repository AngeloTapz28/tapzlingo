import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/features/learn/domain/course.dart';
import 'package:tapzlingo/features/learn/presentation/widgets/lesson_symbol.dart';
import 'package:tapzlingo/features/lesson/domain/typed_answer.dart';

typedef Json = Map<String, dynamic>;

Json _read(String name) =>
    jsonDecode(File('assets/content/$name.json').readAsStringSync()) as Json;

List<Json> _maps(dynamic value) => (value as List).cast<Json>();

/// Checks the content files themselves, so a typing mistake in a lesson
/// fails here instead of reaching a learner.
void main() {
  final units = _maps(_read('curriculum')['units']);
  final lessons = [for (final unit in units) ..._maps(unit['lessons'])];
  final words = _maps(_read('vocabulary')['words']);
  final grammar = _read('grammar')['lessons'] as Json;
  final kanji = (_read('kanji')['lessons'] as Json).map(
    (id, entries) => MapEntry(id, _maps(entries)),
  );
  final strokes = _read('strokes');
  final sounds = _read('sounds')['lessons'] as Json;
  final soundWords = [
    for (final sound in sounds.values) ..._maps((sound as Json)['words']),
  ];
  final dialogues = _read('dialogues')['lessons'] as Json;
  final lines = [
    for (final dialogue in dialogues.values)
      ..._maps((dialogue as Json)['lines']),
  ];
  final sentences = [
    for (final point in grammar.values) ..._maps((point as Json)['sentences']),
  ];

  List<String> kanaIn(Stage stage) => [
    for (final unit in units)
      if (unit['stage'] == stage.name)
        for (final lesson in _maps(unit['lessons']))
          for (final entry
              in (lesson['kana'] as List? ?? const []).cast<List<dynamic>>())
            entry[0] as String,
  ];

  test('every character is read the way the reference table says', () {
    for (final lesson in lessons) {
      for (final entry in (lesson['kana'] as List? ?? const [])) {
        final [character, romaji] = (entry as List).cast<String>();
        final expected = switch (character) {
          'を' || 'ヲ' => 'o (wo)',
          'ぢ' || 'ヂ' => 'ji (di)',
          'づ' || 'ヅ' => 'zu (du)',
          // On their own these are characters, not particles.
          'は' || 'ハ' => 'ha',
          'へ' || 'ヘ' => 'he',
          _ => _romaji(character),
        };
        expect(romaji, expected, reason: character);
      }
    }
  });

  test('all 104 hiragana and katakana, in order', () {
    expect(
      kanaIn(Stage.hiragana).join(),
      'あいうえおかきくけこさしすせそたちつてとなにぬねの'
      'はひふへほまみむめもやゆよらりるれろわをん'
      'がぎぐげござじずぜぞだぢづでどばびぶべぼぱぴぷぺぽ'
      'きゃきゅきょしゃしゅしょちゃちゅちょにゃにゅにょひゃひゅひょみゃみゅみょ'
      'りゃりゅりょぎゃぎゅぎょじゃじゅじょびゃびゅびょぴゃぴゅぴょ',
    );
    expect(
      kanaIn(Stage.katakana).join(),
      'アイウエオカキクケコサシスセソタチツテトナニヌネノ'
      'ハヒフヘホマミムメモヤユヨラリルレロワヲン'
      'ガギグゲゴザジズゼゾダヂヅデドバビブベボパピプペポ'
      'キャキュキョシャシュショチャチュチョニャニュニョヒャヒュヒョミャミュミョ'
      'リャリュリョギャギュギョジャジュジョビャビュビョピャピュピョ',
    );
  });

  test('ids are unique, and every word is taught exactly once', () {
    void unique(Iterable<Object?> ids) =>
        expect(ids.toSet(), hasLength(ids.length));
    unique(units.map((unit) => unit['id']));
    unique(lessons.map((lesson) => lesson['id']));
    unique(words.map((word) => word['id']));
    unique(words.map((word) => word['japanese']));
    unique(sentences.map((sentence) => sentence['id']));
    unique(sentences.map((sentence) => sentence['japanese']));
    unique(sentences.map((sentence) => sentence['english']));
    final points = [
      for (final lesson in lessons)
        if (lesson['grammar'] == true) lesson['id'],
    ];
    expect(points, grammar.keys.toList());
    final kanjiLessons = [
      for (final lesson in lessons)
        if (lesson['kanji'] == true) lesson['id'],
    ];
    expect(kanjiLessons, kanji.keys.toList());
    unique(lines.map((line) => line['id']));
    unique(lines.map((line) => line['japanese']));
    unique(lines.map((line) => line['english']));
    final talks = [
      for (final lesson in lessons)
        if (lesson['dialogue'] == true) lesson['id'],
    ];
    expect(talks, dialogues.keys.toList());
    final soundLessons = [
      for (final lesson in lessons)
        if (lesson['sound'] == true) lesson['id'],
    ];
    expect(soundLessons, sounds.keys.toList());
    unique(soundWords.map((word) => word['id']));
    unique(soundWords.map((word) => word['japanese']));
    final all = kanji.values.expand((entries) => entries);
    unique(all.map((entry) => entry['character']));
    unique([
      for (final entry in all)
        for (final word in _maps(entry['words'])) word['japanese'],
    ]);
    final taught = [
      for (final lesson in lessons) ...(lesson['words'] as List? ?? const []),
    ];
    unique(taught);
    expect(taught.toSet(), words.map((word) => word['id']).toSet());
  });

  test('all fourteen topics are present and have an icon', () {
    final topics = units.where((unit) => unit['stage'] == Stage.words.name);
    expect(topics.map((unit) => unit['title']), [
      'Greetings',
      'Numbers',
      'Days and months',
      'Family',
      'Food',
      'Animals',
      'Colors',
      'Places',
      'Transportation',
      'Everyday objects',
      'Telling the time',
      'Weather',
      'Body and health',
      'Daily routine',
    ]);
    for (final unit in topics) {
      expect(lessonIcons, contains(unit['icon']), reason: '${unit['id']}');
    }
  });

  test('lessons stay small enough for beginners', () {
    for (final lesson in lessons) {
      // A conversation is eight short lines, checked by itself.
      if (lesson['dialogue'] == true) continue;
      final size =
          ((lesson['kana'] ??
                      lesson['words'] ??
                      kanji[lesson['id']] ??
                      (sounds[lesson['id']] as Json?)?['words'] ??
                      (grammar[lesson['id']] as Json)['sentences'])
                  as List<dynamic>)
              .length;
      expect(size, inInclusiveRange(3, 6), reason: '${lesson['id']}');
    }
  });

  /// Every Japanese text, with its reading and romaji.
  final texts = [
    for (final word in words) ...[
      word,
      if (word['example'] != null) word['example'] as Json,
    ],
    ...sentences,
    for (final entries in kanji.values)
      for (final entry in entries) ..._maps(entry['words']),
    ...lines,
  ];

  test('sound words need their mark, and misspellings sound different', () {
    for (final MapEntry(key: id, value: point) in sounds.entries) {
      for (final word in _maps((point as Json)['words'])) {
        final japanese = word['japanese'] as String;
        final romaji = word['romaji'] as String;
        final wrong = (word['wrong'] as Json).cast<String, String>();
        expect(japanese, contains(point['symbol']), reason: id);
        expect(romaji, _romaji(japanese), reason: japanese);
        expect(word['english'], isNotEmpty);
        expect(wrong, hasLength(3), reason: japanese);
        for (final MapEntry(:key, :value) in wrong.entries) {
          expect(value, _romaji(key), reason: '$japanese: $key');
        }
        // Compared as typed answers are, so none could be marked wrong when
        // it is right.
        for (final other in wrong.values) {
          expect(sameReading(other, romaji), isFalse, reason: '$romaji $other');
        }
        expect({romaji, ...wrong.values}, hasLength(4), reason: japanese);
      }
    }
  });

  test('conversations are eight lines and take turns', () {
    for (final MapEntry(key: id, :value) in dialogues.entries) {
      final talk = _maps((value as Json)['lines']);
      expect(talk, hasLength(8), reason: id);
      for (var i = 1; i < talk.length; i++) {
        expect(
          talk[i]['isLearner'],
          isNot(talk[i - 1]['isLearner']),
          reason: '$id, line ${i + 1}',
        );
      }
    }
  });

  test('kanji have readings in the right script, a level and words', () {
    for (final entry in kanji.values.expand((entries) => entries)) {
      final on = (entry['on'] as List).cast<String>();
      final kun = (entry['kun'] as List).cast<String>();
      expect([...on, ...kun], isNotEmpty, reason: '$entry');
      expect(on.join(), matches(r'^[ァ-ヶー]*$'), reason: '$entry');
      expect(kun.join(), matches(r'^[ぁ-ゖ]*$'), reason: '$entry');
      expect(entry['level'], matches(r'^N[1-5]$'));
      final words = _maps(entry['words']);
      expect(words, hasLength(2));
      for (final word in words) {
        expect(word['japanese'], contains(entry['character']));
      }
    }
  });

  test('every single character can be written, with the right strokes', () {
    final book = strokes['strokes'] as Json;
    for (final lesson in lessons) {
      for (final entry in (lesson['kana'] as List? ?? const [])) {
        final character = (entry as List).first as String;
        if (character.length == 1) expect(book, contains(character));
      }
    }
    // Counted by hand, apart from the data.
    const counts =
        '一1二2三3四5五4六4七2八2九2十2百6千3万3円4半5日4月4火4水4木4'
        '金8土3年6時10今4山3川3雨8天4気6人2男7女3子3友4父4母5先6生5学8'
        '上3下3左5右5中4大3小3高10安6新13見7行6来7食9飲12本5語14読14書10聞14';
    final expected = {
      for (final match in RegExp(r'(\D)(\d+)').allMatches(counts))
        match[1]!: int.parse(match[2]!),
    };
    expect(expected, hasLength(60));
    for (final entry in kanji.values.expand((entries) => entries)) {
      final character = entry['character'] as String;
      expect(
        (book[character] as List).length,
        expected[character],
        reason: character,
      );
    }
    expect(strokes['credit'], contains('KanjiVG'));
    expect(strokes['credit'], contains('by-sa/3.0'));
  });

  test('grammar covers everything a beginner course should', () {
    final symbols = [
      for (final point in grammar.values) (point as Json)['symbol'],
    ];
    expect(symbols, [
      'です', 'か', 'ます', 'を', 'が', 'に', 'に', 'で', //
      'ません', 'じゃ', 'ました', 'でした',
    ]);
  });

  test('each gap has one answer and three different wrong choices', () {
    for (final sentence in [...sentences, ...lines]) {
      final tokens = _tokens(sentence['reading'] as String);
      final wrong = [
        for (final word in (sentence['wrong'] as List).cast<String>())
          word.split('=').first,
      ];
      final gap = sentence['gap'] as int;
      expect(gap, inInclusiveRange(0, tokens.length - 1), reason: '$sentence');
      expect({...wrong, tokens[gap]}, hasLength(4), reason: '$sentence');
      // は can stand where が, を or に is right, and に where へ is, so none
      // of these may ever be marked wrong.
      if (['が', 'を', 'に', 'で'].contains(tokens[gap])) {
        expect(wrong, isNot(contains('は')), reason: '$sentence');
        expect(wrong, isNot(contains('へ')), reason: '$sentence');
      }
    }
  });

  test('changed forms agree with their romaji', () {
    for (final point in grammar.values) {
      for (final change in _maps((point as Json)['changes'])) {
        expect(
          change['romaji'],
          _tokens(change['to'] as String).map(_romaji).join(' '),
          reason: '$change',
        );
        expect(change['from'], isNot(change['to']));
      }
    }
  });

  test('nothing is blank', () {
    for (final text in texts) {
      for (final field in ['japanese', 'reading', 'romaji', 'english']) {
        final value = text[field] as String;
        expect(value.trim(), value, reason: '$text');
        expect(value, isNotEmpty, reason: '$text');
      }
    }
  });

  test('readings are kana only and agree with the Japanese', () {
    for (final text in texts) {
      final reading = _bare(text['reading'] as String);
      final japanese = _bare(text['japanese'] as String);
      expect(reading, matches(r'^[ぁ-ゖァ-ヶー]+$'), reason: '$text');
      // Kana in the text must appear unchanged; kanji may read as any
      // hiragana. This catches a wrong particle, ending or missing word.
      final pattern = japanese.replaceAll(RegExp('[一-龯々]+'), '[ぁ-ゖ]+');
      expect(reading, matches('^$pattern\$'), reason: '$text');
    }
  });

  test('romaji agrees with the reading', () {
    // は is said "wa" inside these two fixed greetings.
    const fixed = {'こんにちは': 'konnichiwa', 'こんばんは': 'konbanwa'};
    for (final text in texts) {
      final reading = text['reading'] as String;
      final expected =
          fixed[reading] ??
          reading
              .replaceAll(RegExp('[、。]'), '')
              .split(' ')
              .map(_romaji)
              .join(' ');
      final actual = (text['romaji'] as String).toLowerCase().replaceAll(
        RegExp('[,.?]'),
        '',
      );
      expect(actual, expected, reason: '$text');
    }
  });

  test('each example uses the word it illustrates', () {
    for (final word in words) {
      final example = word['example'] as Json?;
      if (example == null) continue;
      // 黄色 appears as 黄色い, so matching the start is enough.
      expect(
        example['japanese'],
        contains(word['japanese']),
        reason: '${word['id']}',
      );
    }
  });
}

List<String> _tokens(String reading) => reading.replaceAll('。', '').split(' ');

String _bare(String text) => text.replaceAll(RegExp('[ 、。]'), '');

const _table = {
  'あ': 'a', 'い': 'i', 'う': 'u', 'え': 'e', 'お': 'o', //
  'か': 'ka', 'き': 'ki', 'く': 'ku', 'け': 'ke', 'こ': 'ko',
  'が': 'ga', 'ぎ': 'gi', 'ぐ': 'gu', 'げ': 'ge', 'ご': 'go',
  'さ': 'sa', 'し': 'shi', 'す': 'su', 'せ': 'se', 'そ': 'so',
  'ざ': 'za', 'じ': 'ji', 'ず': 'zu', 'ぜ': 'ze', 'ぞ': 'zo',
  'た': 'ta', 'ち': 'chi', 'つ': 'tsu', 'て': 'te', 'と': 'to',
  'だ': 'da', 'で': 'de', 'ど': 'do',
  'な': 'na', 'に': 'ni', 'ぬ': 'nu', 'ね': 'ne', 'の': 'no',
  'は': 'ha', 'ひ': 'hi', 'ふ': 'fu', 'へ': 'he', 'ほ': 'ho',
  'ば': 'ba', 'び': 'bi', 'ぶ': 'bu', 'べ': 'be', 'ぼ': 'bo',
  'ぱ': 'pa', 'ぴ': 'pi', 'ぷ': 'pu', 'ぺ': 'pe', 'ぽ': 'po',
  'ま': 'ma', 'み': 'mi', 'む': 'mu', 'め': 'me', 'も': 'mo',
  'や': 'ya', 'ゆ': 'yu', 'よ': 'yo',
  'ら': 'ra', 'り': 'ri', 'る': 'ru', 'れ': 're', 'ろ': 'ro',
  'わ': 'wa', 'を': 'o', 'ん': 'n',
  'しゃ': 'sha', 'しゅ': 'shu', 'しょ': 'sho',
  'ちゃ': 'cha', 'ちゅ': 'chu', 'ちょ': 'cho',
  'じゃ': 'ja', 'じゅ': 'ju', 'じょ': 'jo',
  'きゃ': 'kya', 'きゅ': 'kyu', 'きょ': 'kyo',
  'ぎゃ': 'gya', 'ぎゅ': 'gyu', 'ぎょ': 'gyo',
  'にゃ': 'nya', 'にゅ': 'nyu', 'にょ': 'nyo',
  'ひゃ': 'hya', 'ひゅ': 'hyu', 'ひょ': 'hyo',
  'びゃ': 'bya', 'びゅ': 'byu', 'びょ': 'byo',
  'みゃ': 'mya', 'みゅ': 'myu', 'みょ': 'myo',
  'りゃ': 'rya', 'りゅ': 'ryu', 'りょ': 'ryo',
  'ぴゃ': 'pya', 'ぴゅ': 'pyu', 'ぴょ': 'pyo',
};

/// A plain table lookup, written separately from the content.
String _romaji(String word) {
  const particles = {'は': 'wa', 'へ': 'e'};
  if (particles[word] case final particle?) return particle;
  final kana = String.fromCharCodes([
    for (final code in word.codeUnits)
      code >= 0x30A1 && code <= 0x30F6 ? code - 0x60 : code,
  ]);
  final out = StringBuffer();
  for (var i = 0; i < kana.length; i++) {
    if (kana[i] == 'ー') {
      final soFar = out.toString();
      out.write(soFar[soFar.length - 1]);
      continue;
    }
    if (kana[i] == 'っ') {
      final next = _table[kana[i + 1]]!;
      out.write(next.startsWith('ch') ? 't' : next[0]);
      continue;
    }
    final pair = i + 1 < kana.length ? _table[kana.substring(i, i + 2)] : null;
    if (pair != null) {
      out.write(pair);
      i++;
      continue;
    }
    out.write(_table[kana[i]] ?? '<${kana[i]}>');
    final next = i + 1 < kana.length ? kana[i + 1] : '';
    if (kana[i] == 'ん' && next != '' && 'あいうえおやゆよ'.contains(next)) {
      out.write("'");
    }
  }
  return out.toString();
}
