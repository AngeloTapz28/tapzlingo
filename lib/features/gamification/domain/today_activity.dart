class TodayActivity {
  const TodayActivity({
    this.lessons = 0,
    this.repeats = 0,
    this.perfect = 0,
    this.practices = 0,
    this.xp = 0,
    this.studyXp = 0,
    this.newItems = 0,
    this.hasNewLessons = true,
    this.hasPastLessons = false,
  });

  /// Lessons finished today, repeats included.
  final int lessons;
  final int repeats;
  final int perfect;

  /// Practice sessions finished today.
  final int practices;

  /// All XP earned today, and the part that came from studying
  /// rather than from quest rewards.
  final int xp;
  final int studyXp;

  /// Characters and words from lessons finished for the first time today.
  final int newItems;

  /// Whether any lesson with characters or words was new when today began.
  final bool hasNewLessons;

  /// Whether any lesson was finished before today.
  final bool hasPastLessons;
}
