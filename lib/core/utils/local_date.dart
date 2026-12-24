/// A calendar day with no time or time zone.
///
/// Streaks count the learner's own days, so they are stored like this rather
/// than as timestamps: travelling or a clock change cannot shift past days.
class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day);

  factory LocalDate.from(DateTime time) =>
      LocalDate(time.year, time.month, time.day);

  /// Reads the form that [iso] writes. By hand, because five years of streak
  /// days are read every time a streak is shown.
  factory LocalDate.parse(String iso) => LocalDate(
    int.parse(iso.substring(0, 4)),
    int.parse(iso.substring(5, 7)),
    int.parse(iso.substring(8, 10)),
  );

  final int year;
  final int month;
  final int day;

  // UTC has no daylight saving, so adding days is always exact.
  DateTime get _utc => DateTime.utc(year, month, day);

  int get weekday => _utc.weekday;

  /// Days since 1 January 1970.
  int get dayNumber =>
      _utc.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  int get daysInMonth => DateTime.utc(year, month + 1, 0).day;

  LocalDate addDays(int days) => LocalDate.from(_utc.add(Duration(days: days)));

  LocalDate get startOfWeek => addDays(1 - weekday);

  String get iso =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(LocalDate other) => _order.compareTo(other._order);

  int get _order => (year * 100 + month) * 100 + day;

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => iso;
}
