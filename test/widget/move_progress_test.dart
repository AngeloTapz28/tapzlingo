import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/profile/data/device_progress_picker.dart';
import 'package:tapzlingo/features/profile/data/drift_progress_transfer.dart';
import 'package:tapzlingo/features/profile/domain/progress_file.dart';

import '../support/harness.dart';
import '../support/lesson_robot.dart';

class _FakePicker implements ProgressPicker {
  String? name;
  Uint8List? file;
  bool cancels = false;
  bool fails = false;

  @override
  Future<bool> save(String name, Uint8List bytes) async {
    if (fails) throw StateError('disk full');
    if (cancels) return false;
    this.name = name;
    file = bytes;
    return true;
  }

  @override
  Future<Uint8List?> open() async => cancels ? null : file;
}

void main() {
  // Two devices, each with a database of its own.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late _FakePicker picker;
  setUp(() {
    db = memoryDatabase();
    picker = _FakePicker();
  });

  Future<void> openSettings(WidgetTester tester, {Size? size}) async {
    await pumpApp(
      tester,
      db,
      size: size ?? const Size(1440, 900),
      overrides: [progressPickerProvider.overrideWithValue(picker)],
    );
    LessonRobot(tester).router.go('/profile/settings');
    await settle(tester);
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.pump();
    await tester.tap(find.text(label));
    await settle(tester);
  }

  /// A file with three finished lessons, from another device.
  Future<Uint8List> otherDevice(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        final other = memoryDatabase();
        await seed(other);
        await seedProgress(other);
        final file = await DriftProgressTransfer(other, () => testNow).export();
        await other.close();
        return file;
      }))!;

  Future<int> lessons() async =>
      (await db.select(db.lessonProgress).get()).length;

  testWidgets('saves a file that can be read again', (tester) async {
    await openSettings(tester);
    await press(tester, 'Save to a file');
    expect(picker.name, 'tapzlingo-progress-2026-06-17.json');
    expect(find.textContaining('Progress saved.'), findsOneWidget);
    expect(
      DriftProgressTransfer(db, () => testNow).read(picker.file!).summary.name,
      'Student',
    );
  });

  testWidgets('shows what is in a file, and adds it when told to', (
    tester,
  ) async {
    picker.file = await otherDevice(tester);
    await openSettings(tester);
    await press(tester, 'Load from a file');
    expect(find.textContaining('3 lessons and'), findsOneWidget);
    await press(tester, 'Cancel');
    expect(await lessons(), 0);
    expect(find.byType(SnackBar), findsNothing);

    await press(tester, 'Load from a file');
    await press(tester, 'Add');
    expect(await lessons(), 3);
    expect(find.text('Progress added.'), findsOneWidget);
    LessonRobot(tester).router.go('/home');
    await settle(tester);
    expect(find.text('3 of 119 lessons finished'), findsOneWidget);
  });

  testWidgets('cancelling says nothing', (tester) async {
    picker.cancels = true;
    await openSettings(tester);
    await press(tester, 'Save to a file');
    await press(tester, 'Load from a file');
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('a wrong file or a failed save is explained', (tester) async {
    picker
      ..file = Uint8List.fromList([1, 2, 3])
      ..fails = true;
    await openSettings(tester, size: const Size(320, 640));
    await press(tester, 'Load from a file');
    expect(
      find.textContaining('not a Tapzlingo progress file'),
      findsOneWidget,
    );
    ScaffoldMessenger.of(tester.element(find.text('Save to a file')))
        .clearSnackBars();
    await settle(tester);
    await press(tester, 'Save to a file');
    expect(find.textContaining('That did not work.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
