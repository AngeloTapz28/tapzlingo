import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/features/reminders/domain/reminders.dart';

void main() {
  List<DateTime> plan(DateTime now, {bool studied = false}) =>
      planReminders(now: now, minute: 19 * 60 + 30, studiedToday: studied);

  test('one a day for a week, starting today', () {
    final times = plan(DateTime(2026, 6, 17, 9));
    expect(times, hasLength(7));
    expect(times.first, DateTime(2026, 6, 17, 19, 30));
    expect(times.last, DateTime(2026, 6, 23, 19, 30));
  });

  test('today is skipped after studying, or once the time has passed', () {
    final tomorrow = DateTime(2026, 6, 18, 19, 30);
    expect(plan(DateTime(2026, 6, 17, 9), studied: true).first, tomorrow);
    expect(plan(DateTime(2026, 6, 17, 19, 30)).first, tomorrow);
    expect(plan(DateTime(2026, 6, 17, 22)).first, tomorrow);
  });

  test('crosses the end of a year at the same hour every day', () {
    final times = plan(DateTime(2026, 12, 29, 9));
    expect(times.last, DateTime(2027, 1, 4, 19, 30));
    // Holds across clock changes too, wherever this runs.
    for (var day = 0; day < 365; day++) {
      for (final time in plan(DateTime(2026, 1, 1 + day, 9))) {
        expect((time.hour, time.minute), (19, 30));
      }
    }
  });
}
