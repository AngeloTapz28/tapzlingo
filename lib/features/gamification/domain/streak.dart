import '../../../core/utils/local_date.dart';

class Streak {
  const Streak({required this.length, required this.activeToday});

  /// Counts back from today. If today has no lesson yet, yesterday still
  /// keeps the streak alive: it is only lost once a whole day is missed.
  /// Excused days are stepped over without being counted.
  factory Streak.from(
    Set<LocalDate> activeDays,
    LocalDate today, {
    Set<LocalDate> excused = const {},
  }) {
    final activeToday = activeDays.contains(today);
    var day = activeToday ? today : today.addDays(-1);
    var length = 0;
    while (true) {
      if (activeDays.contains(day)) {
        length++;
      } else if (!excused.contains(day)) {
        break;
      }
      day = day.addDays(-1);
    }
    return Streak(length: length, activeToday: activeToday);
  }

  final int length;
  final bool activeToday;

  bool get atRisk => length > 0 && !activeToday;
}
