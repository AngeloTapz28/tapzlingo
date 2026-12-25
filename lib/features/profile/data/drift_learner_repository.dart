import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../domain/learner.dart';

class DriftLearnerRepository implements LearnerRepository {
  DriftLearnerRepository(this._db, this._clock);

  static const _theme = 'theme';
  static const _goal = 'daily_goal';
  static const _sidebar = 'sidebar_collapsed';
  static const _hearts = 'hearts';
  static const _protection = 'streak_protection';
  static const _avatar = 'avatar';
  static const _soundEffects = 'sound_effects';
  static const _voice = 'voice';
  static const _romaji = 'romaji';
  static const _reminders = 'reminders';
  static const _reminderMinute = 'reminder_minute';

  /// What goes along to another device. The rest suits one device only, such
  /// as the theme, the sound and whether notifications are allowed.
  static const movedSettings = {_goal, _hearts, _protection, _avatar, _romaji};

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<void> ensureProfile() => _db.transaction(() async {
    final existing = await _db.select(_db.users).get();
    if (existing.isNotEmpty) return;
    final now = _clock();
    await _db
        .into(_db.users)
        .insert(
          UsersCompanion.insert(
            id: const Uuid().v4(),
            name: 'Student',
            createdAt: now,
            updatedAt: now,
          ),
        );
  });

  @override
  Stream<LearnerProfile> watchProfile() => _db
      .select(_db.users)
      .watchSingle()
      .map((row) => LearnerProfile(id: row.id, name: row.name));

  @override
  Stream<AppSettings> watchSettings() => _db.select(_db.settings).watch().map((
    rows,
  ) {
    final values = {for (final row in rows) row.key: row.value};
    const defaults = AppSettings();
    return AppSettings(
      // An unknown value (say, from a newer version) means the default.
      theme: ThemeChoice.values.asNameMap()[values[_theme]] ?? defaults.theme,
      goal: DailyGoal.values.asNameMap()[values[_goal]] ?? defaults.goal,
      sidebarCollapsed: values[_sidebar] == 'true',
      hearts: values[_hearts] == 'true',
      streakProtection: values[_protection] != 'false',
      avatar: Avatar.values.asNameMap()[values[_avatar]] ?? defaults.avatar,
      soundEffects: values[_soundEffects] != 'false',
      voice: values[_voice] != 'false',
      romaji: values[_romaji] != 'false',
      reminders: values[_reminders] == 'true',
      reminderMinute:
          int.tryParse(values[_reminderMinute] ?? '') ??
          defaults.reminderMinute,
    );
  });

  @override
  Future<void> rename(String name) => _db
      .update(_db.users)
      .write(UsersCompanion(name: Value(name), updatedAt: Value(_clock())));

  @override
  Future<void> setTheme(ThemeChoice theme) => _put(_theme, theme.name);

  @override
  Future<void> setGoal(DailyGoal goal) => _put(_goal, goal.name);

  @override
  Future<void> setSidebarCollapsed(bool collapsed) =>
      _put(_sidebar, '$collapsed');

  @override
  Future<void> setHearts(bool enabled) => _put(_hearts, '$enabled');

  @override
  Future<void> setStreakProtection(bool enabled) =>
      _put(_protection, '$enabled');

  @override
  Future<void> setAvatar(Avatar avatar) => _put(_avatar, avatar.name);

  @override
  Future<void> setSoundEffects(bool enabled) => _put(_soundEffects, '$enabled');

  @override
  Future<void> setVoice(bool enabled) => _put(_voice, '$enabled');

  @override
  Future<void> setRomaji(bool enabled) => _put(_romaji, '$enabled');

  @override
  Future<void> setReminders(bool enabled) => _put(_reminders, '$enabled');

  @override
  Future<void> setReminderMinute(int minute) =>
      _put(_reminderMinute, '$minute');

  Future<void> _put(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: key, value: value, updatedAt: _clock()),
      );
}

final learnerRepositoryProvider = Provider<LearnerRepository>(
  (ref) => DriftLearnerRepository(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);

final profileProvider = StreamProvider<LearnerProfile>(
  (ref) => ref.watch(learnerRepositoryProvider).watchProfile(),
);

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(learnerRepositoryProvider).watchSettings(),
);

/// Whether words show romaji beside their kana.
final showRomajiProvider = Provider<bool>(
  (ref) => ref.watch(settingsProvider).value?.romaji ?? true,
);
