import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/gamification/data/drift_achievement_repository.dart';
import 'package:tapzlingo/features/gamification/data/drift_attendance_repository.dart';
import 'package:tapzlingo/features/gamification/domain/achievement.dart';
import 'package:tapzlingo/features/learn/data/drift_curriculum_repository.dart';
import 'package:tapzlingo/features/profile/data/drift_learner_repository.dart';

import '../generated_schema/schema.dart';
import '../support/harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final verifier = SchemaVerifier(GeneratedHelper());

  for (final from in [1, 2, 3, 4, 5, 6, 7]) {
    test('version $from upgrades to the current structure', () async {
      final db = AppDatabase(await verifier.startAt(from));
      await verifier.migrateAndValidate(db, 8);
      await db.close();
    });
  }

  test('upgrading keeps everything the learner has done', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute('''
      INSERT INTO users VALUES ('u1', 'Aki', 0, 0);
      INSERT INTO settings VALUES ('content_version', '2', 0);
      INSERT INTO settings VALUES ('theme', 'dark', 0);
      INSERT INTO courses VALUES ('ja-beginner', 'Old');
      INSERT INTO units VALUES ('hira-1', 'ja-beginner', 0, 'Old', 'Old');
      INSERT INTO lessons VALUES ('hira-a', 'hira-1', 0, 'Old', 'Old', 10);
      INSERT INTO kana_characters VALUES ('あ', 'hiragana', 'a', 'hira-a', 0);
      INSERT INTO lesson_progress VALUES ('hira-a', '2026-06-16', 1.0, 1, 0);
      INSERT INTO xp_transactions VALUES ('x1', 10, 'lesson', '2026-06-16', 0);
      INSERT INTO streak_days VALUES ('2026-06-16', 0);
    ''');

    final db = AppDatabase(DatabaseConnection(schema.newConnection().executor));
    await seed(db);

    final learner = DriftLearnerRepository(db, () => testNow);
    final progress = progressAt(db, testNow);
    final course = await DriftCurriculumRepository(
      db,
      rootBundle,
      () => testNow,
    ).watchCourse().first;
    expect((await learner.watchProfile().first).name, 'Aki');
    expect((await learner.watchSettings().first).theme.name, 'dark');
    expect(await progress.watchTotalXp().first, 10);
    final card = await DriftAttendanceRepository(db, () => testNow).load();
    expect(card.lessonDays, hasLength(1));
    expect(card.excusedDays, isEmpty);
    // Achievements earned before they existed are given at the next start.
    expect(await DriftAchievementRepository(db, () => testNow).unlockEarned(), [
      Achievement.firstLesson,
      Achievement.perfectLesson,
    ]);
    expect(course.lessons, hasLength(119));
    expect(course.lessonById('hira-a')!.isComplete, isTrue);
    expect(course.current?.id, 'hira-ka');
    await db.close();
  });
}
