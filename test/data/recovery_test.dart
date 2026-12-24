import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/database/database_files.dart';
import 'package:tapzlingo/core/utils/local_date.dart';

import '../support/harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late DatabaseFiles files;
  setUp(() async {
    folder = await Directory.systemTemp.createTemp('tapzlingo_files');
    files = DatabaseFiles(() async => folder);
  });
  tearDown(() => folder.delete(recursive: true));

  File file(String name) => File('${folder.path}/$name');
  File main() => file('$databaseName.sqlite');
  File backup() => file('$databaseName-backup.sqlite');

  // Opened in the background, as the real app does.
  AppDatabase open([File? at]) =>
      AppDatabase(NativeDatabase.createInBackground(at ?? main()));

  Future<int> xpIn(AppDatabase db) =>
      progressAt(db, testNow).watchTotalXp().first;

  Future<void> earn(AppDatabase db) => progressAt(
    db,
    testNow,
  ).recordLessonCompletion(lessonId: 'hira-a', xp: 10, accuracy: 0.5);

  /// Overwrites the middle of the file, keeping its header readable.
  void damage(File target) {
    final bytes = target.readAsBytesSync();
    for (var i = 4096; i < bytes.length; i++) {
      bytes[i] = 0xAA;
    }
    target.writeAsBytesSync(bytes);
  }

  final today = LocalDate.from(DateTime.now());

  test('a backup holds everything, once a day', () async {
    final db = open();
    await seed(db);
    await earn(db);
    expect(await files.backupTime(), isNull);
    await files.backUp(db, today);
    final copy = open(backup());
    expect(await xpIn(copy), 10);
    await copy.checkHealth();
    await copy.close();

    await earn(db);
    await files.backUp(db, today);
    final same = open(backup());
    expect(await xpIn(same), 10, reason: 'already made today');
    await same.close();
    await files.backUp(db, today.addDays(1));
    final next = open(backup());
    // Half XP for the repeat, and 5 for finishing two lessons.
    expect(await xpIn(next), 20);
    await next.close();
    await db.close();
  });

  test('damage is noticed, and never replaces a good backup', () async {
    var db = open();
    await seed(db);
    await earn(db);
    await files.backUp(db, today);
    await db.close();
    damage(main());

    db = open();
    await expectLater(db.checkHealth(), throwsA(anything));
    await expectLater(files.backUp(db, today.addDays(1)), throwsA(anything));
    await db.close();
    final copy = open(backup());
    expect(await xpIn(copy), 10);
    await copy.close();
  });

  test('restoring brings the backup back and keeps the old file', () async {
    var db = open();
    await seed(db);
    await earn(db);
    await files.backUp(db, today);
    await db.close();
    damage(main());
    final damaged = main().readAsBytesSync();

    await files.restoreBackup(testNow);
    db = open();
    await db.checkHealth();
    expect(await xpIn(db), 10);
    await db.close();
    final kept = file(
      '$databaseName-kept-${testNow.millisecondsSinceEpoch}.sqlite',
    );
    expect(kept.readAsBytesSync(), damaged);
    expect(backup().existsSync(), isTrue);
  });

  test('starting fresh is empty, and keeps both old files', () async {
    var db = open();
    await seed(db);
    await earn(db);
    await files.backUp(db, today);
    await db.close();
    await files.startFresh(testNow);
    db = open();
    await seed(db);
    expect(await xpIn(db), 0);
    await db.close();
    expect(await files.backupTime(), isNull);
    final kept = folder.listSync().where((f) => f.path.contains('-kept-'));
    expect(kept, hasLength(2));
  });

  test('a file from a newer app is refused and left alone', () async {
    final db = open();
    await seed(db);
    await earn(db);
    await db.close();
    final raw = sqlite.sqlite3.open(main().path)
      ..execute('PRAGMA user_version = 99')
      ..execute('PRAGMA wal_checkpoint(TRUNCATE)');
    raw.close();
    final before = main().readAsBytesSync();

    final older = open();
    await expectLater(
      older.checkHealth(),
      throwsA(isA<NewerDatabaseException>()),
    );
    await older.close();
    expect(main().readAsBytesSync(), before);
  });

  test('a lesson survives the app being killed right after', () async {
    final db = open();
    await seed(db);
    await earn(db);
    // Copying the live files is what a sudden stop would leave on disk.
    final crash = Directory('${folder.path}/crash')..createSync();
    for (final ending in ['', '-wal', '-shm']) {
      final from = File('${main().path}$ending');
      if (!from.existsSync()) continue;
      final Uint8List bytes;
      try {
        bytes = from.readAsBytesSync();
      } on FileSystemException {
        continue; // The shared index is locked, and is rebuilt when missing.
      }
      File('${crash.path}/db.sqlite$ending').writeAsBytesSync(bytes);
    }
    final after = open(File('${crash.path}/db.sqlite'));
    await after.checkHealth();
    expect(await xpIn(after), 10);
    await after.close();
    await db.close();
  });

  test('two windows can save at the same time', () async {
    void setup(CommonDatabase db) => db
      ..execute('PRAGMA journal_mode = WAL')
      ..execute('PRAGMA busy_timeout = 5000');
    AppDatabase window() =>
        AppDatabase(NativeDatabase.createInBackground(main(), setup: setup));
    final first = window();
    await seed(first);
    final second = window();
    await seed(second);
    await Future.wait([
      for (var i = 0; i < 10; i++) ...[
        for (final db in [first, second])
          progressAt(db, testNow).recordPractice(xp: 1, results: const {}),
      ],
    ]);
    final rows = await first
        .customSelect(
          'SELECT COUNT(*) AS n FROM xp_transactions WHERE source = ?',
          variables: [Variable.withString('practice')],
        )
        .getSingle();
    expect(rows.read<int>('n'), 20);
    await first.close();
    await second.close();
  });
}
