import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

import 'tables.dart';

part 'app_database.g.dart';

const databaseName = 'tapzlingo';

/// The file was written by a later version of the app. Opening it anyway
/// could lose what that version saved.
class NewerDatabaseException implements Exception {
  const NewerDatabaseException(this.found, this.supported);

  final int found;
  final int supported;

  @override
  String toString() =>
      'The database is version $found, but this app only knows $supported.';
}

/// SQLite found damage in the file.
class DamagedDatabaseException implements Exception {
  const DamagedDatabaseException(this.details);

  final String details;

  @override
  String toString() => 'The database is damaged: $details';
}

@DriftDatabase(
  tables: [
    Courses,
    Units,
    Lessons,
    KanaCharacters,
    Vocabulary,
    SoundPoints,
    SoundWords,
    GrammarPoints,
    GrammarSentences,
    GrammarChanges,
    KanjiCharacters,
    KanjiWords,
    Dialogues,
    DialogueLines,
    Users,
    Settings,
    LessonProgress,
    XpTransactions,
    StreakDays,
    QuestRewards,
    AchievementUnlocks,
    ReviewSchedules,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from > to) throw NewerDatabaseException(from, to);
      if (from < 2) await _rebuildContentTables(migrator);
      if (from < 3) {
        await migrator.addColumn(streakDays, streakDays.excused);
        await migrator.createTable(questRewards);
        await migrator.createTable(achievementUnlocks);
      }
      if (from < 4) await migrator.createTable(reviewSchedules);
      if (from < 5) {
        await migrator.createTable(grammarPoints);
        await migrator.createTable(grammarSentences);
        await migrator.createTable(grammarChanges);
      }
      if (from < 6) {
        await migrator.createTable(kanjiCharacters);
        await migrator.createTable(kanjiWords);
      }
      if (from < 7) {
        await migrator.createTable(dialogues);
        await migrator.createTable(dialogueLines);
      }
      if (from < 8) {
        await migrator.createTable(soundPoints);
        await migrator.createTable(soundWords);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Content tables only hold a copy of the bundled lessons, so an upgrade
  /// can replace them. Clearing the version makes the app import them again.
  /// Learner tables must never be handled this way.
  Future<void> _rebuildContentTables(Migrator migrator) async {
    final tables = <TableInfo<Table, Object?>>[
      courses,
      units,
      lessons,
      kanaCharacters,
      vocabulary,
    ];
    for (final table in tables.reversed) {
      await migrator.deleteTable(table.actualTableName);
    }
    for (final table in tables) {
      await migrator.createTable(table);
    }
    await customStatement("DELETE FROM settings WHERE key = 'content_version'");
  }

  /// Damage can hide in parts of the file that are rarely read, so the whole
  /// structure is checked at start-up. It takes milliseconds.
  Future<void> checkHealth() async {
    final List<QueryRow> rows;
    try {
      rows = await customSelect('PRAGMA quick_check(1)').get();
    } on DriftRemoteException catch (error, stack) {
      // The database runs in the background. What went wrong is wrapped each
      // time it crosses over, so more than once if it began on this side.
      Object cause = error;
      while (cause is DriftRemoteException) {
        cause = cause.remoteCause;
      }
      Error.throwWithStackTrace(cause, stack);
    }
    final result = rows.first.data.values.first;
    if (result != 'ok') throw DamagedDatabaseException('$result');
  }

  static QueryExecutor _open() => driftDatabase(
    name: databaseName,
    // Application support, not Documents: learners should not find a
    // database file among their own documents on desktop.
    native: const DriftNativeOptions(
      databaseDirectory: getApplicationSupportDirectory,
      setup: _configure,
    ),
    // Only used for browser builds, which serve to try the app out.
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );

  /// A write-ahead log keeps reading fast while something is being saved. The
  /// timeout lets a second window wait its turn instead of failing.
  static void _configure(CommonDatabase database) => database
    ..execute('PRAGMA journal_mode = WAL')
    ..execute('PRAGMA busy_timeout = 5000');
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
