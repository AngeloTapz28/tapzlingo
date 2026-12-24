/// The next reminders to schedule: one a day at [minute] past midnight.
///
/// Today is skipped once the learner has studied, or if the time has passed.
/// Only a week is planned, and opening the app plans afresh, so someone who
/// has stopped using it is not reminded forever.
List<DateTime> planReminders({
  required DateTime now,
  required int minute,
  required bool studiedToday,
}) {
  DateTime on(int day) =>
      DateTime(now.year, now.month, now.day + day, minute ~/ 60, minute % 60);
  final startsToday = !studiedToday && on(0).isAfter(now);
  final first = startsToday ? 0 : 1;
  return [for (var day = first; day < first + 7; day++) on(day)];
}

abstract interface class ReminderScheduler {
  /// False on platforms that cannot show a notification at a set time.
  bool get isSupported;

  /// Asks the learner to allow notifications. False if they do not.
  Future<bool> requestPermission();

  /// Replaces everything scheduled before. An empty list cancels all.
  Future<void> replaceAll(List<DateTime> times);
}
