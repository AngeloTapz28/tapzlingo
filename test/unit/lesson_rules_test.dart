import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/features/lesson/domain/exercise.dart';
import 'package:tapzlingo/features/lesson/domain/lesson_session.dart';
import 'package:tapzlingo/features/lesson/domain/sentence_order.dart';
import 'package:tapzlingo/features/lesson/domain/typed_answer.dart';

void main() {
  group('typed readings', () {
    for (final (typed, expected) in [
      ('shi', 'shi'), ('si', 'shi'), ('tu', 'tsu'), ('hu', 'fu'), //
      ('SHI ', 'shi'), ('し', 'shi '), ('zyuu', 'juu'), ('jyuu', 'juu'),
      ('jū', 'juu'), ('gakko\u0304', 'gakkou'), ('gakkō', 'gakkou'),
      ('ookii', 'ookii'), ('ōkii', 'ookii'), ('kinyoubi', "kin'youbi"),
      ('ohayougozaimasu', 'ohayou gozaimasu'), ('ネコ', 'ねこ'),
      ('sya', 'sha'), ('cha', 'tya'), ('matchi', 'macchi'),
      ('koohii', 'コーヒー'),
    ]) {
      final same = switch ((typed, expected)) {
        // Kana only matches the kana reading, listed separately.
        ('し', _) || ('koohii', _) => false,
        // A combining accent is a different character from "ō".
        ('gakko\u0304', _) => false,
        _ => true,
      };
      test('"$typed" for "$expected" is ${same ? 'right' : 'wrong'}', () {
        expect(sameReading(typed, expected), same);
      });
    }

    test('a dash makes a vowel long, as on a Japanese keyboard', () {
      expect(sameReading('ke-ki', 'keeki'), isTrue);
      expect(sameReading('ko-hi-', 'koohii'), isTrue);
      expect(sameReading('suーpaー', 'suupaa'), isTrue);
      // Between words it is only a dash.
      expect(sameReading('ohayou-gozaimasu', 'ohayou gozaimasu'), isTrue);
      expect(sameReading('su-pa', 'suupaa'), isFalse);
      expect(sameReading('ko-hi', 'koohii'), isFalse);
    });

    test('different sounds and lengths stay wrong', () {
      expect(sameReading('ki', 'ka'), isFalse);
      expect(sameReading('ojisan', 'ojiisan'), isFalse);
      expect(sameReading('kite', 'kitte'), isFalse);
      expect(sameReading('', 'a'), isFalse);
      expect(sameReading('...', 'a'), isFalse);
      expect(sameReading('chi', 'shi'), isFalse);
      expect(sameReading('ji', 'chi'), isFalse);
    });
  });

  group('Japanese word order', () {
    final model = japaneseTiles('げつようび に がっこう へ いきます。');

    test('phrases may swap when particles stay attached', () {
      expect(isValidJapaneseOrder(model, model), isTrue);
      expect(
        isValidJapaneseOrder(['がっこう', 'へ', 'げつようび', 'に', 'いきます'], model),
        isTrue,
      );
    });

    test('wrong particle, early verb and missing words are wrong', () {
      for (final wrong in [
        ['がっこう', 'に', 'げつようび', 'へ', 'いきます'],
        ['いきます', 'げつようび', 'に', 'がっこう', 'へ'],
        ['げつようび', 'に', 'がっこう', 'へ'],
        <String>[],
      ]) {
        expect(isValidJapaneseOrder(wrong, model), isFalse, reason: '$wrong');
      }
    });

    test('の keeps its two words together', () {
      final desk = japaneseTiles('ほん は つくえ の うえ に あります');
      expect(
        isValidJapaneseOrder([
          'つくえ', 'の', 'うえ', 'に', 'ほん', 'は', 'あります', //
        ], desk),
        isTrue,
      );
      expect(
        isValidJapaneseOrder([
          'うえ', 'の', 'つくえ', 'に', 'ほん', 'は', 'あります', //
        ], desk),
        isFalse,
      );
    });

    test('tips point at the actual mistake', () {
      expect(
        japaneseOrderTip(['いきます', 'がっこう', 'へ'], model),
        contains('end with the verb'),
      );
      expect(
        japaneseOrderTip(['へ', 'がっこう', 'いきます'], model),
        contains('after the word'),
      );
    });
  });

  test('a word for time moves by itself, but not away from its particle', () {
    final yesterday = japaneseTiles('きのう えいが を みました。');
    expect(
      isValidJapaneseOrder(['えいが', 'を', 'きのう', 'みました'], yesterday),
      isTrue,
    );
    final rainy = japaneseTiles('きのう は あめ でした。');
    expect(isValidJapaneseOrder(['は', 'きのう', 'あめ', 'でした'], rainy), isFalse);
    expect(isValidJapaneseOrder(rainy, rainy), isTrue);
  });

  test('from and until keep to their word, and counts may move', () {
    final ticket = japaneseTiles('きょうと まで いちまい おねがいします。');
    expect(
      isValidJapaneseOrder([
        'いちまい', 'きょうと', 'まで', 'おねがいします', //
      ], ticket),
      isTrue,
    );
    expect(
      isValidJapaneseOrder([
        'まで', 'きょうと', 'いちまい', 'おねがいします', //
      ], ticket),
      isFalse,
    );
  });

  test('English allows a moved time or place, nothing else', () {
    final model = englishTiles('I drink coffee every morning.');
    bool ok(String text) => isValidEnglishOrder(text.split(' '), model);
    expect(ok('I drink coffee every morning'), isTrue);
    expect(ok('every morning I drink coffee'), isTrue);
    expect(ok('coffee drink I every morning'), isFalse);
    expect(ok('I drink coffee'), isFalse);
    expect(
      isValidEnglishOrder(
        'call a taxi please'.split(' '),
        englishTiles('Please call a taxi.'),
      ),
      isTrue,
    );
  });

  group('session', () {
    TypeExercise question(String reading) =>
        TypeExercise(prompt: '?', readings: [reading], solution: reading);
    const right = Grade(isCorrect: true, solution: '');
    const wrong = Grade(isCorrect: false, solution: '');

    test('a wrong answer returns at the end and lowers accuracy once', () {
      final steps = [question('a'), question('b')];
      var s = LessonSession.start(steps, hearts: false);
      s = s.answer(wrong).next();
      expect(s.current, steps[1]);
      expect(s.progress, 0);
      s = s.answer(right).next();
      expect(s.current, steps[0]);
      s = s.answer(wrong).next();
      s = s.answer(right).next();
      expect(s.phase, SessionPhase.finished);
      expect(s.accuracy, 0.5);
      expect(s.isPerfect, isFalse);
      expect(s.progress, 1);
    });

    test('all right first time is perfect', () {
      var s = LessonSession.start([question('a')], hearts: true);
      s = s.answer(right).next();
      expect((s.accuracy, s.isPerfect, s.hearts), (1.0, true, 5));
    });

    test('five wrong answers use up the hearts, but learning goes on', () {
      var s = LessonSession.start([
        for (var i = 0; i < 6; i++) question('$i'),
      ], hearts: true);
      for (var i = 0; i < 5; i++) {
        expect(s.phase, SessionPhase.asking);
        s = s.answer(wrong).next();
      }
      expect(s.phase, SessionPhase.outOfHearts);
      s = s.continueWithoutHearts();
      expect((s.phase, s.hearts), (SessionPhase.asking, null));
      // The fifth mistake is still asked again: 1 left plus 5 returning.
      expect(s.queue, hasLength(6));
    });
  });
}
