enum ThemeChoice {
  system('System'),
  light('Light'),
  dark('Dark');

  const ThemeChoice(this.label);
  final String label;
}

/// Daily XP targets a learner can choose from.
enum DailyGoal {
  light(10, 'Easy start', 'About one lesson a day'),
  regular(20, 'Regular class', 'One or two lessons a day'),
  serious(30, 'Extra credit', 'Two or three lessons a day'),
  intense(50, 'Honor roll', 'Three to five lessons a day');

  const DailyGoal(this.xp, this.label, this.description);
  final int xp;
  final String label;
  final String description;
}

class LearnerProfile {
  const LearnerProfile({required this.id, required this.name});

  static const maxNameLength = 24;

  final String id;
  final String name;
}

/// Names are saved in the database, so never rename one.
enum Avatar {
  egg('Egg teacher'),
  cat('Paw'),
  flower('Flower'),
  star('Star'),
  rocket('Rocket'),
  music('Music');

  const Avatar(this.label);
  final String label;
}

class AppSettings {
  const AppSettings({
    this.theme = ThemeChoice.system,
    this.goal = DailyGoal.regular,
    this.sidebarCollapsed = false,
    this.hearts = false,
    this.streakProtection = true,
    this.avatar = Avatar.egg,
    this.soundEffects = true,
    this.voice = true,
    this.romaji = true,
    this.reminders = false,
    this.reminderMinute = 19 * 60,
  });

  final ThemeChoice theme;
  final DailyGoal goal;
  final bool sidebarCollapsed;

  /// Off by default: the limit is a game for those who want it.
  final bool hearts;

  /// Whether absence notes cover missed days.
  final bool streakProtection;
  final Avatar avatar;
  final bool soundEffects;

  /// Whether Japanese is ever said aloud.
  final bool voice;

  /// Whether words show romaji beside their kana.
  final bool romaji;
  final bool reminders;

  /// Minutes past midnight.
  final int reminderMinute;
}

abstract interface class LearnerRepository {
  /// Creates the local learner the first time the app opens.
  Future<void> ensureProfile();

  Stream<LearnerProfile> watchProfile();
  Stream<AppSettings> watchSettings();

  Future<void> rename(String name);
  Future<void> setTheme(ThemeChoice theme);
  Future<void> setGoal(DailyGoal goal);
  Future<void> setSidebarCollapsed(bool collapsed);
  Future<void> setHearts(bool enabled);
  Future<void> setStreakProtection(bool enabled);
  Future<void> setAvatar(Avatar avatar);
  Future<void> setSoundEffects(bool enabled);
  Future<void> setVoice(bool enabled);
  Future<void> setRomaji(bool enabled);
  Future<void> setReminders(bool enabled);
  Future<void> setReminderMinute(int minute);
}
