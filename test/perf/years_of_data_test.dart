@Tags(['perf'])
library;

import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/utils/local_date.dart';
import 'package:tapzlingo/features/gamification/data/drift_achievement_repository.dart';
import 'package:tapzlingo/features/gamification/data/drift_attendance_repository.dart';
import 'package:tapzlingo/features/learn/data/drift_curriculum_repository.dart';
import 'package:tapzlingo/features/practice/data/drift_review_repository.dart';

import '../support/harness.dart';

/// Five years of heavy daily use must still feel instant.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('screens and saving stay fast after five years', () async {
    final folder = await Directory.systemTemp.createTemp('tapzlingo_perf');
    addTearDown(() => folder.delete(recursive: true));
    final db = AppDatabase(NativeDatabase(File('${folder.path}/db.sqlite')));
    addTearDown(db.close);
    await seed(db);
    final today = LocalDate.from(testNow);
    final random = Random(1);
    await db.batch((batch) {
      for (var day = 1; day <= 5 * 365; day++) {
        final date = today.addDays(-day);
        batch.insert(
          db.streakDays,
          StreakDaysCompanion.insert(day: date.iso, createdAt: testNow),
        );
        for (var entry = 0; entry < 12; entry++) {
          batch.insert(
            db.xpTransactions,
            XpTransactionsCompanion.insert(
              id: '$day-$entry',
              amount: 5 + random.nextInt(10),
              source: ['lesson', 'repeat', 'practice', 'quest'][entry % 4],
              earnedOn: date.iso,
              createdAt: testNow,
            ),
          );
        }
      }
    });
    for (final lesson in await db.select(db.lessons).get()) {
      await db
          .into(db.lessonProgress)
          .insert(
            LessonProgressCompanion.insert(
              lessonId: lesson.id,
              firstCompletedOn: today.addDays(-400).iso,
              bestAccuracy: 1,
              completions: 3,
              updatedAt: testNow,
            ),
          );
    }
    await DriftReviewRepository(db, () => testNow).enrol(today);

    final progress = progressAt(db, testNow);
    final achievements = DriftAchievementRepository(db, () => testNow);
    final slow = <String>[];
    Future<void> measure(
      String name,
      int limit,
      Future<Object?> Function() work,
    ) async {
      final times = <int>[];
      for (var i = 0; i < 9; i++) {
        final watch = Stopwatch()..start();
        await work();
        times.add(watch.elapsedMicroseconds);
      }
      times.sort();
      final typical = times[4] / 1000;
      // The middle of nine runs, so one disk hiccup cannot fail the test.
      // ignore: avoid_print
      print('${name.padRight(18)} ${typical.toStringAsFixed(1)} ms');
      if (typical > limit) slow.add('$name took $typical ms');
    }

    await measure('total XP', 50, () => progress.watchTotalXp().first);
    await measure('today', 50, () => progress.watchActivity(today).first);
    await measure(
      'week',
      50,
      () => progress.watchDailyXp(today.startOfWeek, today).first,
    );
    await measure('statistics', 100, () => achievements.watchStats().first);
    await measure(
      'attendance',
      100,
      () async => (await DriftAttendanceRepository(
        db,
        () => testNow,
      ).load()).longestStreak,
    );
    await measure(
      'course',
      150,
      () => DriftCurriculumRepository(
        db,
        rootBundle,
        () => testNow,
      ).watchCourse().first,
    );
    await measure(
      'saving a lesson',
      400,
      () => progress.recordLessonCompletion(
        lessonId: 'hira-a',
        xp: 10,
        accuracy: 1,
        results: const {'kana:あ': true, 'kana:い': false},
      ),
    );
    expect(slow, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
