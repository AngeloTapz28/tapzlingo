import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/app/bootstrap.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/core/database/database_files.dart';
import 'package:tapzlingo/core/utils/local_date.dart';

import '../support/harness.dart';

class _FakeFiles implements DatabaseFiles {
  _FakeFiles({this.backup});

  final DateTime? backup;
  final calls = <String>[];

  @override
  Future<DateTime?> backupTime() async => backup;

  @override
  Future<void> backUp(AppDatabase database, LocalDate today) async =>
      calls.add('back up');

  @override
  Future<void> restoreBackup(DateTime now) async => calls.add('restore');

  @override
  Future<void> startFresh(DateTime now) async => calls.add('start fresh');
}

void main() {
  /// The app fails to open its data until something was repaired.
  Future<void> open(
    WidgetTester tester,
    _FakeFiles files, {
    Object error = const DamagedDatabaseException('test'),
    bool isPhone = true,
  }) {
    final db = memoryDatabase();
    return pumpApp(
      tester,
      db,
      size: isPhone ? const Size(390, 844) : const Size(1440, 900),
      files: files,
      // A repair closes the first database, and the app opens another.
      reopen: memoryDatabase,
      overrides: [
        bootstrapProvider.overrideWith(
          (Ref ref) async => files.calls.isEmpty ? throw error : null,
        ),
      ],
    );
  }

  testWidgets('a damaged file offers the backup, after asking', (tester) async {
    final files = _FakeFiles(backup: DateTime(2026, 6, 16));
    await open(tester, files);
    expect(find.text('Tapzlingo could not start'), findsOneWidget);
    await tester.tap(find.text('Restore backup from Tue, Jun 16'));
    await settle(tester);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(files.calls, isEmpty);
    await tester.tap(find.text('Restore backup from Tue, Jun 16'));
    await settle(tester);
    await tester.tap(find.text('Restore'));
    await settle(tester);
    expect(files.calls.first, 'restore');
    expect(find.text('Tapzlingo could not start'), findsNothing);
  });

  testWidgets('without a backup, only a fresh start is offered', (
    tester,
  ) async {
    final files = _FakeFiles();
    await open(tester, files);
    expect(find.textContaining('Restore backup'), findsNothing);
    await tester.tap(find.text('Start fresh'));
    await settle(tester);
    expect(find.textContaining('stays on this device'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Start fresh').last);
    await settle(tester);
    expect(files.calls.first, 'start fresh');
  });

  testWidgets('data from a newer version only asks for an update', (
    tester,
  ) async {
    await open(
      tester,
      _FakeFiles(backup: testNow),
      error: const NewerDatabaseException(99, 4),
    );
    expect(find.text('Please update Tapzlingo'), findsOneWidget);
    expect(find.text('Start fresh'), findsNothing);
    expect(find.textContaining('Restore backup'), findsNothing);
  });

  testWidgets('a normal start makes the daily backup', (tester) async {
    final files = _FakeFiles();
    await pumpApp(tester, memoryDatabase(), files: files);
    expect(find.text('Start learning'), findsOneWidget);
    expect(files.calls, ['back up']);
  });
}
