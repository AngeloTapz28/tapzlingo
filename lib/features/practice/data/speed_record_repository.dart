import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';

/// Keeps the best speed round.
class SpeedRecordRepository {
  SpeedRecordRepository(this._db, this._clock);

  /// The key it is saved under. It moves along with the learner's progress,
  /// where the higher score wins.
  static const key = 'speed_best';

  final AppDatabase _db;
  final Clock _clock;

  static int scoreIn(String? value) => int.tryParse(value ?? '') ?? 0;

  Selectable<int> get _best => (_db.select(
    _db.settings,
  )..where((row) => row.key.equals(key))).map((row) => scoreIn(row.value));

  Stream<int> watch() => _best.watchSingleOrNull().map((best) => best ?? 0);

  Future<void> save(int score) => _db.transaction(() async {
    final best = await _best.getSingleOrNull() ?? 0;
    await _db
        .into(_db.settings)
        .insertOnConflictUpdate(
          SettingsCompanion.insert(
            key: key,
            value: '${max(best, score)}',
            updatedAt: _clock(),
          ),
        );
  });
}

final speedRecordRepositoryProvider = Provider<SpeedRecordRepository>(
  (ref) => SpeedRecordRepository(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);

final speedRecordProvider = StreamProvider<int>(
  (ref) => ref.watch(speedRecordRepositoryProvider).watch(),
);
