import 'dart:math';

import '../../../core/utils/local_date.dart';
import 'streak.dart';

/// Every day with a lesson, and every missed day covered by an absence note.
///
/// Notes protect a streak: a missed day covered by one does not break it, but
/// does not add to it either. Everything here is worked out from the days
/// themselves, so there is no separate counter to fall out of step.
class Attendance {
  const Attendance({this.lessonDays = const {}, this.excusedDays = const {}});

  static const startingNotes = 1;
  static const maxNotes = 2;

  /// Another note is earned each time a streak grows by this many days.
  static const daysPerNote = 7;

  final Set<LocalDate> lessonDays;
  final Set<LocalDate> excusedDays;

  Streak streakOn(LocalDate today) =>
      Streak.from(lessonDays, today, excused: excusedDays);

  int get longestStreak => _replay().longest;
  int get notes => _replay().notes;

  LocalDate? get firstDay =>
      lessonDays.isEmpty ? null : _sorted(lessonDays).first;

  /// The missed days that notes should cover now. Empty when nothing was
  /// missed, and also when there are too few notes: spending them without
  /// saving the streak would be a waste.
  List<LocalDate> daysToExcuse(LocalDate today) {
    if (lessonDays.isEmpty) return const [];
    final last = _sorted({...lessonDays, ...excusedDays}).last;
    final missed = <LocalDate>[];
    var day = last.addDays(1);
    while (day.compareTo(today) < 0) {
      if (missed.length == notes) return const [];
      missed.add(day);
      day = day.addDays(1);
    }
    return missed;
  }

  ({int longest, int notes}) _replay() {
    var run = 0;
    var longest = 0;
    var notes = startingNotes;
    LocalDate? previous;
    for (final day in _sorted({...lessonDays, ...excusedDays})) {
      if (previous != null && day != previous.addDays(1)) run = 0;
      if (lessonDays.contains(day)) {
        run++;
        longest = max(longest, run);
        if (run % daysPerNote == 0) notes = min(maxNotes, notes + 1);
      } else {
        notes = max(0, notes - 1);
      }
      previous = day;
    }
    return (longest: longest, notes: notes);
  }

  static List<LocalDate> _sorted(Set<LocalDate> days) => days.toList()..sort();
}
