import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/database/app_database.dart';

import '../support/harness.dart';

/// Every page must work as the very first one, as when a link opens the app
/// or a browser page is reloaded.
void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  for (final (link, content) in const [
    ('/play/hira-ta', 'New character'),
    ('/play/nothing', 'See all lessons'),
    ('/review/review', 'Check'),
    ('/review/flashcards', 'Show answer'),
    ('/review/listening', 'What do you hear?'),
    ('/review/mistakes', 'Nothing to practice here'),
    ('/home/attendance', 'Attendance card'),
    ('/learn/lesson/hira-a', 'Practice again'),
    ('/learn/lesson/grammar-ga', 'Start lesson'),
    ('/play/grammar-ga', 'How it works'),
    ('/learn/lesson/kanji-week-1', 'JLPT N5'),
    ('/play/kanji-week-1', 'New character'),
    ('/review/writing', 'Write it, stroke by stroke'),
    ('/learn/lesson/talk-plans', 'Play the conversation'),
    ('/play/talk-plans', 'Read and listen'),
    ('/learn/chart', 'Character chart'),
    ('/learn/words', 'Word list'),
    ('/practice', 'Your memory'),
    ('/speed', 'Speed round'),
    ('/leaderboard', 'This week\'s ranking'),
    ('/profile', 'Edit profile'),
    ('/profile/achievements', '2 of 14 achievements'),
    ('/profile/settings', 'Appearance'),
    ('/nowhere', 'Page not found'),
  ]) {
    testWidgets('$link opens by itself', (tester) async {
      await tester.runAsync(() async {
        await seed(db);
        await seedProgress(db);
      });
      tester.platformDispatcher.defaultRouteNameTestValue = link;
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
      await pumpApp(tester, db, speech: FakeSpeech(available: true));
      expect(find.text(content), findsWidgets);
    });
  }
}
