import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/utils/local_date.dart';
import 'package:tapzlingo/features/gamification/domain/level.dart';
import 'package:tapzlingo/features/gamification/domain/streak.dart';

void main() {
  const today = LocalDate(2026, 3, 1);

  group('LocalDate', () {
    test('crosses month, leap day and year boundaries', () {
      expect(today.addDays(-1), const LocalDate(2026, 2, 28));
      expect(
        const LocalDate(2028, 2, 28).addDays(1),
        const LocalDate(2028, 2, 29),
      );
      expect(
        const LocalDate(2026, 12, 31).addDays(1),
        const LocalDate(2027, 1, 1),
      );
    });

    test('is exact across a whole year of clock changes', () {
      var day = const LocalDate(2026, 1, 1);
      for (var i = 0; i < 365; i++) {
        day = day.addDays(1);
      }
      expect(day, const LocalDate(2027, 1, 1));
    });

    test('round-trips through text', () {
      expect(LocalDate.parse(today.iso), today);
      expect(today.iso, '2026-03-01');
    });

    test('week starts on Monday', () {
      expect(today.startOfWeek, const LocalDate(2026, 2, 23));
      expect(
        const LocalDate(2026, 2, 23).startOfWeek,
        const LocalDate(2026, 2, 23),
      );
    });
  });

  group('Streak', () {
    Set<LocalDate> daysAgo(List<int> offsets) => {
      for (final offset in offsets) today.addDays(-offset),
    };

    test('is zero with no activity', () {
      final streak = Streak.from({}, today);
      expect(streak.length, 0);
      expect(streak.atRisk, isFalse);
    });

    test('counts consecutive days including today', () {
      final streak = Streak.from(daysAgo([0, 1, 2]), today);
      expect(streak.length, 3);
      expect(streak.atRisk, isFalse);
    });

    test('survives until today is over, but is at risk', () {
      final streak = Streak.from(daysAgo([1, 2]), today);
      expect(streak.length, 2);
      expect(streak.atRisk, isTrue);
    });

    test('is lost after a full missed day', () {
      expect(Streak.from(daysAgo([2, 3, 4]), today).length, 0);
    });

    test('stops at a gap', () {
      expect(Streak.from(daysAgo([0, 1, 3, 4]), today).length, 2);
    });
  });

  group('Level', () {
    test('changes exactly at each threshold', () {
      expect(Level.fromXp(0).number, 1);
      expect(Level.fromXp(49).number, 1);
      expect(Level.fromXp(50).number, 2);
      expect(Level.fromXp(124).number, 2);
      expect(Level.fromXp(125).number, 3);
    });

    test('reports progress inside the level', () {
      final level = Level.fromXp(60);
      expect(level.xpIntoLevel, 10);
      expect(level.xpForLevel, 75);
      expect(level.xpToNext, 65);
    });
  });
}
