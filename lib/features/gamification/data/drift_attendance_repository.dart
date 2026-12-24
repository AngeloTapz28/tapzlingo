import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/local_date.dart';
import '../domain/attendance.dart';
import '../domain/progress_repository.dart';

class DriftAttendanceRepository implements AttendanceRepository {
  DriftAttendanceRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  static Attendance _toAttendance(List<StreakDayRow> rows) => Attendance(
    lessonDays: {
      for (final row in rows)
        if (!row.excused) LocalDate.parse(row.day),
    },
    excusedDays: {
      for (final row in rows)
        if (row.excused) LocalDate.parse(row.day),
    },
  );

  @override
  Stream<Attendance> watch() =>
      _db.select(_db.streakDays).watch().map(_toAttendance);

  Future<Attendance> load() async =>
      _toAttendance(await _db.select(_db.streakDays).get());

  @override
  Future<void> excuseMissedDays(LocalDate today) => _db.transaction(() async {
    for (final day in (await load()).daysToExcuse(today)) {
      await _db
          .into(_db.streakDays)
          .insert(
            StreakDaysCompanion.insert(
              day: day.iso,
              excused: const Value(true),
              createdAt: _clock(),
            ),
          );
    }
  });

  /// A lesson always wins over an absence note for the same day.
  Future<void> stamp(LocalDate day) => _db
      .into(_db.streakDays)
      .insertOnConflictUpdate(
        StreakDaysCompanion.insert(
          day: day.iso,
          excused: const Value(false),
          createdAt: _clock(),
        ),
      );
}

final attendanceRepositoryProvider = Provider<AttendanceRepository>(
  (ref) => DriftAttendanceRepository(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);

final attendanceProvider = StreamProvider<Attendance>(
  (ref) => ref.watch(attendanceRepositoryProvider).watch(),
);
