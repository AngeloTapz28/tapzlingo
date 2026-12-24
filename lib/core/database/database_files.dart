import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../utils/local_date.dart';
import 'app_database.dart';

/// Looks after the database file: a daily copy, and a way back if the file is
/// ever damaged. Nothing here deletes a learner's data.
class DatabaseFiles {
  const DatabaseFiles(this._folder);

  final Future<Directory> Function() _folder;

  Future<File> _file(String name) async =>
      File('${(await _folder()).path}${Platform.pathSeparator}$name');

  Future<File> get _database => _file('$databaseName.sqlite');
  Future<File> get _backup => _file('$databaseName-backup.sqlite');

  /// When the backup was made, or null if there is none.
  Future<DateTime?> backupTime() async {
    final backup = await _backup;
    return backup.existsSync() ? backup.lastModifiedSync() : null;
  }

  /// Copies the database once a day. SQLite reads every page while copying,
  /// so a damaged database fails here and leaves the last good copy alone.
  Future<void> backUp(AppDatabase database, LocalDate today) async {
    final made = await backupTime();
    if (made != null && LocalDate.from(made) == today) return;
    final fresh = await _file('$databaseName-backup.tmp');
    if (fresh.existsSync()) fresh.deleteSync();
    await database.customStatement('VACUUM INTO ?', [fresh.path]);
    await fresh.rename((await _backup).path);
  }

  /// Puts the backup in place of the damaged database, which is kept.
  /// The database must be closed first.
  Future<void> restoreBackup(DateTime now) async {
    await _setAside(now);
    await (await _backup).copy((await _database).path);
  }

  /// Makes way for a new, empty database. The old one and its backup are kept.
  Future<void> startFresh(DateTime now) async {
    await _setAside(now);
    final backup = await _backup;
    if (backup.existsSync()) {
      await backup.rename((await _keptName(now, '-backup.sqlite')).path);
    }
  }

  Future<File> _keptName(DateTime now, String ending) =>
      _file('$databaseName-kept-${now.millisecondsSinceEpoch}$ending');

  /// The write-ahead files belong to the database, so they move along.
  Future<void> _setAside(DateTime now) async {
    final path = (await _database).path;
    for (final ending in ['', '-wal', '-shm']) {
      final file = File('$path$ending');
      if (!file.existsSync()) continue;
      await file.rename((await _keptName(now, '.sqlite$ending')).path);
    }
  }
}

/// Null in a browser, which has no files to look after.
final databaseFilesProvider = Provider<DatabaseFiles?>(
  (ref) => kIsWeb ? null : const DatabaseFiles(getApplicationSupportDirectory),
);
