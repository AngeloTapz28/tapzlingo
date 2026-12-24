import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/local_date.dart';
import '../../learn/data/drift_curriculum_repository.dart';
import '../domain/practice_book.dart';
import '../domain/review_state.dart';

class DriftReviewRepository implements ReviewRepository {
  DriftReviewRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  static ReviewState _toState(ReviewRow row) => ReviewState(
    itemId: row.itemId,
    step: row.step,
    dueOn: LocalDate.parse(row.dueOn),
    mistakes: row.mistakes,
    isMissed: row.isMissed,
    seenAt: row.updatedAt,
  );

  @override
  Stream<List<ReviewState>> watchAll() => _db
      .select(_db.reviewSchedules)
      .watch()
      .map((rows) => rows.map(_toState).toList());

  @override
  Future<void> enrol(LocalDate dueOn) => _db.customInsert(
    '''
    INSERT OR IGNORE INTO review_schedules
      (item_id, step, due_on, mistakes, is_missed, updated_at)
    SELECT item.id, 0, ?1, 0, 0, ?2 FROM (
      SELECT 'kana:' || character AS id, lesson_id FROM kana_characters
      UNION ALL SELECT 'word:' || id, lesson_id FROM vocabulary
      UNION ALL SELECT 'sound:' || id, lesson_id FROM sound_words
      UNION ALL SELECT 'kanji:' || character, lesson_id FROM kanji_characters
      UNION ALL SELECT 'grammar:' || id, lesson_id FROM grammar_sentences
      UNION ALL SELECT 'talk:' || id, lesson_id FROM dialogue_lines
    ) item
    JOIN lesson_progress p ON p.lesson_id = item.lesson_id
    ''',
    variables: [
      Variable.withString(dueOn.iso),
      Variable.withDateTime(_clock()),
    ],
    updates: {_db.reviewSchedules},
  );

  @override
  Future<void> record(Map<String, bool> results) => _db.transaction(() async {
    final now = _clock();
    final rows = await (_db.select(
      _db.reviewSchedules,
    )..where((row) => row.itemId.isIn(results.keys))).get();
    for (final row in rows) {
      final next = _toState(row)
          .answered(isCorrect: results[row.itemId]!, now: now);
      await _db
          .into(_db.reviewSchedules)
          .insertOnConflictUpdate(
            ReviewSchedulesCompanion.insert(
              itemId: next.itemId,
              step: next.step,
              dueOn: next.dueOn.iso,
              mistakes: next.mistakes,
              isMissed: next.isMissed,
              updatedAt: now,
            ),
          );
    }
  });
}

final reviewRepositoryProvider = Provider<ReviewRepository>(
  (ref) => DriftReviewRepository(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);

final reviewsProvider = StreamProvider<List<ReviewState>>(
  (ref) => ref.watch(reviewRepositoryProvider).watchAll(),
);

final practiceBookProvider = FutureProvider<PracticeBook>(
  (ref) async => PracticeBook.from(
    await ref.watch(courseProvider.future),
    await ref.watch(reviewsProvider.future),
  ),
);
