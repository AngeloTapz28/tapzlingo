import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/features/lesson/presentation/widgets/answer_tile.dart';

import 'harness.dart';

/// Plays the speed round with the first three rows of hiragana.
class SpeedRobot {
  const SpeedRobot(this.tester);

  static const _sounds = {
    'あ': 'a', 'い': 'i', 'う': 'u', 'え': 'e', 'お': 'o', //
    'か': 'ka', 'き': 'ki', 'く': 'ku', 'け': 'ke', 'こ': 'ko',
    'さ': 'sa', 'し': 'shi', 'す': 'su', 'せ': 'se', 'そ': 'so',
  };

  final WidgetTester tester;

  String get asked =>
      _sounds.keys.singleWhere((kana) => find.text(kana).evaluate().isNotEmpty);

  List<AnswerTile> get tiles =>
      tester.widgetList<AnswerTile>(find.byType(AnswerTile)).toList();

  /// Where the right answer is, or the first wrong one.
  int place({bool right = true}) =>
      tiles.indexWhere((tile) => (tile.label == _sounds[asked]) == right);

  /// Answers without waiting for the next question.
  Future<void> tap({bool right = true}) async {
    await tester.tap(find.byType(AnswerTile).at(place(right: right)));
    await tester.pump();
  }

  Future<void> answer({bool right = true}) async {
    await tap(right: right);
    await tester.pump(Duration(milliseconds: right ? 310 : 1210));
  }

  Future<void> runOut() async {
    await tester.pump(const Duration(seconds: 60));
    await settle(tester);
  }
}
