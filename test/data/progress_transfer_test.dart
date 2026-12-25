import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/database/app_database.dart';
import 'package:tapzlingo/features/gamification/data/drift_attendance_repository.dart';
import 'package:tapzlingo/features/profile/data/drift_learner_repository.dart';
import 'package:tapzlingo/features/profile/data/drift_progress_transfer.dart';
import 'package:tapzlingo/features/profile/domain/learner.dart';
import 'package:tapzlingo/features/profile/domain/progress_file.dart';

import '../support/harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Two devices, each with a database of its own.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final tomorrow = testNow.add(const Duration(days: 1));
  late AppDatabase laptop;
  late AppDatabase phone;
  setUp(() async {
    laptop = memoryDatabase();
    phone = memoryDatabase();
    await seed(laptop);
    await seed(phone);
  });
  tearDown(() async {
    await laptop.close();
    await phone.close();
  });

  DriftProgressTransfer transfer(AppDatabase db) =>
      DriftProgressTransfer(db, () => testNow);

  Future<void> move(AppDatabase from, AppDatabase to) async =>
      transfer(to).add(transfer(to).read(await transfer(from).export()));

  /// Everything a learner owns, in an order that does not depend on when it
  /// was written.
  Future<Map<String, Object?>> contents(AppDatabase db) async {
    final file = jsonDecode(
      utf8.decode(await transfer(db).export()),
    ) as Map<String, dynamic>;
    return {
      for (final MapEntry(:key, :value) in file.entries)
        if (key != 'user')
          key: value is List
              ? (value.map((row) => jsonEncode(row)).toList()..sort())
              : value,
    };
  }

  Future<int> xp(AppDatabase db) =>
      progressAt(db, testNow).watchTotalXp().first;

  Future<void> finish(
    AppDatabase db,
    String lesson, {
    DateTime? on,
    double accuracy = 0.9,
  }) => progressAt(
    db,
    on ?? testNow,
  ).recordLessonCompletion(lessonId: lesson, xp: 10, accuracy: accuracy);

  test('a new device ends up with exactly the same progress', () async {
    await seedProgress(laptop);
    final learner = DriftLearnerRepository(laptop, () => tomorrow);
    await learner.rename('Aki 🍳');
    await learner.setGoal(DailyGoal.serious);
    await learner.setAvatar(Avatar.rocket);
    await learner.setTheme(ThemeChoice.dark);

    await move(laptop, phone);
    expect(await contents(phone), await contents(laptop));
    final moved = DriftLearnerRepository(phone, () => testNow);
    expect((await moved.watchProfile().first).name, 'Aki 🍳');
    final settings = await moved.watchSettings().first;
    expect(settings.goal, DailyGoal.serious);
    expect(settings.avatar, Avatar.rocket);
    expect(settings.theme, ThemeChoice.system, reason: 'stays per device');
  });

  test('says what is in the file before it is loaded', () async {
    await seedProgress(laptop);
    final file = transfer(phone).read(await transfer(laptop).export());
    expect(file.summary.name, 'Student');
    expect(file.summary.lessons, 3);
    expect(file.summary.xp, await xp(laptop));
    expect(file.summary.savedAt, testNow);
    expect(await xp(phone), 0);
  });

  test('two devices add up, and doing it again changes nothing', () async {
    final yesterday = testNow.subtract(const Duration(days: 1));
    await finish(laptop, 'hira-a', on: yesterday, accuracy: 1);
    await finish(phone, 'hira-a', accuracy: 0.5);
    await finish(phone, 'hira-ka');
    final total = await xp(laptop) + await xp(phone);

    await move(laptop, phone);
    expect(await xp(phone), total);
    final lessons = {
      for (final row in await phone.select(phone.lessonProgress).get())
        row.lessonId: row,
    };
    expect(lessons.keys, {'hira-a', 'hira-ka'});
    expect(lessons['hira-a']!.bestAccuracy, 1);
    expect(lessons['hira-a']!.firstCompletedOn, '2026-06-16');
    final days = await DriftAttendanceRepository(phone, () => testNow).load();
    expect(days.lessonDays, hasLength(2));

    final once = await contents(phone);
    await move(laptop, phone);
    expect(await contents(phone), once);
    await move(phone, laptop);
    expect(await contents(laptop), once);
    await move(laptop, phone);
    expect(await contents(phone), once);
  });

  test('homework done on both devices is paid once', () async {
    for (final db in [laptop, phone]) {
      await finish(db, 'hira-a', accuracy: 1);
      await finish(db, 'hira-ka', accuracy: 1);
      await finish(db, 'hira-sa', accuracy: 1);
    }
    Future<int> paid() async => (await phone.select(phone.xpTransactions).get())
        .where((row) => row.source == 'quest')
        .length;
    final before = await paid();
    expect(before, greaterThan(0));
    await move(laptop, phone);
    expect(await paid(), before);
    await move(laptop, phone);
    expect(await paid(), before);
  });

  test('a lesson wins over an absence note, on either side', () async {
    Future<void> day(AppDatabase db, {required bool excused}) => db
        .into(db.streakDays)
        .insert(
          StreakDaysCompanion.insert(
            day: '2026-06-10',
            excused: Value(excused),
            createdAt: testNow,
          ),
        );
    await day(laptop, excused: false);
    await day(phone, excused: true);
    final note = await transfer(phone).export();
    await move(laptop, phone);
    await transfer(laptop).add(transfer(laptop).read(note));
    for (final db in [laptop, phone]) {
      expect((await db.select(db.streakDays).get()).single.excused, isFalse);
    }
  });

  test('keeps what is remembered best, unless it was missed since', () async {
    for (final db in [laptop, phone]) {
      await finish(db, 'hira-a');
    }
    Future<void> set(
      AppDatabase db,
      String kana,
      int step,
      DateTime at, {
      bool isMissed = false,
    }) =>
        (db.update(
          db.reviewSchedules,
        )..where((row) => row.itemId.equals('kana:$kana'))).write(
          ReviewSchedulesCompanion(
            step: Value(step),
            updatedAt: Value(at),
            isMissed: Value(isMissed),
          ),
        );
    await set(laptop, 'あ', 4, testNow);
    await set(phone, 'あ', 0, tomorrow);
    await set(laptop, 'い', 1, tomorrow, isMissed: true);
    await set(phone, 'い', 3, testNow);
    await move(laptop, phone);
    final steps = {
      for (final row in await phone.select(phone.reviewSchedules).get())
        row.itemId: row.step,
    };
    expect(steps['kana:あ'], 4);
    expect(steps['kana:い'], 1);
  });

  test('a name is only replaced by one that was chosen later', () async {
    final mine = DriftLearnerRepository(phone, () => tomorrow);
    await mine.rename('Mika');
    await move(laptop, phone);
    expect((await mine.watchProfile().first).name, 'Mika');
    await DriftLearnerRepository(
      laptop,
      () => tomorrow.subtract(const Duration(hours: 1)),
    ).rename('Aki');
    await move(laptop, phone);
    expect((await mine.watchProfile().first).name, 'Mika');
    await move(phone, laptop);
    expect(
      (await DriftLearnerRepository(
        laptop,
        () => testNow,
      ).watchProfile().first).name,
      'Mika',
    );
  });

  group('a file from outside', () {
    late Map<String, dynamic> file;
    setUp(() async {
      await seedProgress(laptop);
      file = jsonDecode(
        utf8.decode(await transfer(laptop).export()),
      ) as Map<String, dynamic>;
    });

    Uint8List bytes(Object? value) => utf8.encode(jsonEncode(value));
    Map<String, dynamic> first(String table) =>
        (file[table] as List).first as Map<String, dynamic>;

    test('is refused if it is not ours', () {
      for (final wrong in [
        Uint8List(0),
        Uint8List.fromList([0xff, 0xd8, 0xff]),
        utf8.encode('hello'),
        bytes([1, 2]),
        bytes({'app': 'other'}),
        bytes({'app': 'tapzlingo'}),
      ]) {
        expect(
          () => transfer(phone).read(wrong),
          throwsA(isA<UnreadableProgressException>()),
        );
      }
    });

    test('is refused with any wrong value in it', () {
      final changes = <String, void Function()>{
        'a missing table': () => file.remove('days'),
        'no such day': () => first('days')['day'] = '2026-02-31',
        'not a day': () => first('xp')['earnedOn'] = 'yesterday',
        'too much XP': () => first('xp')['amount'] = 1000000,
        'XP taken away': () => first('xp')['amount'] = -5,
        'XP as text': () => first('xp')['amount'] = '10',
        'a score above 100%': () => first('lessons')['bestAccuracy'] = 2,
        'an unknown step': () => first('reviews')['step'] = 99,
        'an empty name': () => (file['user'] as Map)['name'] = ' ',
        'an endless name': () => (file['user'] as Map)['name'] = 'a' * 5000,
      };
      final original = jsonEncode(file);
      for (final MapEntry(key: what, value: change) in changes.entries) {
        file = jsonDecode(original) as Map<String, dynamic>;
        change();
        expect(
          () => transfer(phone).read(bytes(file)),
          throwsA(isA<UnreadableProgressException>()),
          reason: what,
        );
      }
    });

    test('is refused if it comes from a newer version', () {
      file['version'] = 2;
      expect(
        () => transfer(phone).read(bytes(file)),
        throwsA(isA<NewerProgressException>()),
      );
    });

    test('cannot change what does not move', () async {
      final setting = {'updatedAt': tomorrow.millisecondsSinceEpoch};
      file['settings'] = [
        {'key': 'content_version', 'value': '999', ...setting},
        {'key': 'reminders', 'value': 'true', ...setting},
      ];
      final before = await phone.select(phone.settings).get();
      await transfer(phone).add(transfer(phone).read(bytes(file)));
      expect(await phone.select(phone.settings).get(), before);
    });
  });
}
