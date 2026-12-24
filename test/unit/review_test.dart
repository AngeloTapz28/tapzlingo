import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/utils/local_date.dart';
import 'package:tapzlingo/features/learn/domain/course.dart';
import 'package:tapzlingo/features/practice/domain/practice_book.dart';
import 'package:tapzlingo/features/practice/domain/review_state.dart';

void main() {
  final start = DateTime(2026, 1, 1, 9);
  DateTime on(int day) => DateTime(2026, 1, 1 + day, 9);
  LocalDate date(int day) => LocalDate.from(on(day));

  ReviewState fresh([String id = 'kana:あ']) => ReviewState(
    itemId: id,
    step: 0,
    dueOn: date(1),
    mistakes: 0,
    isMissed: false,
    seenAt: start,
  );

  test('right answers on time stretch the gap to four months', () {
    var state = fresh();
    var day = 1;
    final gaps = <int>[];
    for (var i = 0; i < 8; i++) {
      state = state.answered(isCorrect: true, now: on(day));
      final due = state.dueOn.dayNumber - date(day).dayNumber;
      gaps.add(due);
      day += due;
    }
    expect(gaps, [3, 7, 14, 30, 60, 120, 120, 120]);
    expect(state.memory, Memory.strong);
  });

  test('a right answer before the due date changes no schedule', () {
    final early = fresh().answered(isCorrect: true, now: start);
    expect((early.step, early.dueOn), (0, date(1)));
  });

  test('a wrong answer halves the step and returns tomorrow', () {
    var state = fresh();
    for (final day in [1, 4, 11, 25]) {
      state = state.answered(isCorrect: true, now: on(day));
    }
    expect(state.step, 4);
    // Even when it was not due yet.
    state = state.answered(isCorrect: false, now: on(26));
    expect((state.step, state.dueOn, state.mistakes), (2, date(27), 1));
    expect(state.isMissed, isTrue);
    // A correction the same day clears the mistake but not the review.
    state = state.answered(isCorrect: true, now: on(26));
    expect((state.isMissed, state.dueOn), (false, date(27)));
  });

  PracticeEntry entry(ReviewState state, {Kana kana = const Kana('あ', 'a')}) =>
      PracticeEntry(
        state: state,
        stage: Stage.hiragana,
        kana: kana,
        lesson: const Lesson(
          id: 'l',
          number: 1,
          title: '',
          subtitle: '',
          xpReward: 10,
          isComplete: true,
        ),
      );

  test('missed items come first, then due ones, then the least recent', () {
    ReviewState make(
      String id, {
      int due = 9,
      bool missed = false,
      int seen = 5,
    }) => ReviewState(
      itemId: id,
      step: 1,
      dueOn: date(due),
      mistakes: 0,
      isMissed: missed,
      seenAt: on(seen),
    );
    final book = PracticeBook([
      for (var i = 0; i < 20; i++) entry(make('recent$i')),
      for (var i = 0; i < 4; i++) entry(make('old$i', seen: 0)),
      for (var i = 0; i < 3; i++) entry(make('due$i', due: 5)),
      for (var i = 0; i < 3; i++) entry(make('missed$i', missed: true)),
    ]);
    final picked = book
        .pick(
          PracticeMode.hiragana,
          date(5),
          Random(1),
          canSay: (_) => true,
          canWrite: (_) => true,
        )
        .map((entry) => entry.state.itemId.replaceAll(RegExp(r'\d'), ''));
    expect(picked.where((id) => id == 'missed'), hasLength(3));
    expect(picked.where((id) => id == 'due'), hasLength(3));
    expect(picked.where((id) => id == 'old'), hasLength(4));
    expect(book.dueCount(date(5)), 3);
    expect(book.nextDue(date(5)), (date(9), 27));
  });

  test('only real sound differences are used for listening', () {
    final book = PracticeBook([
      entry(fresh(), kana: const Kana('を', 'o (wo)')),
      entry(fresh()),
    ]);
    expect(
      book.available(
        PracticeMode.listening,
        date(0),
        canSay: (_) => true,
        canWrite: (_) => true,
      ),
      hasLength(1),
    );
    expect(
      book.available(
        PracticeMode.listening,
        date(0),
        canSay: (_) => false,
        canWrite: (_) => true,
      ),
      isEmpty,
    );
  });

  test('XP grows with right answers and is capped', () {
    int xp(int right, int wrong) => PracticeBook.xpFor({
      for (var i = 0; i < right; i++) 'r$i': true,
      for (var i = 0; i < wrong; i++) 'w$i': false,
    });
    expect([xp(1, 0), xp(4, 6), xp(10, 0), xp(15, 0)], [1, 2, 5, 5]);
    expect(xp(0, 3), 1);
  });

  test('six simulated months: weak items get more, none are forgotten', () {
    final random = Random(42);
    // Half are easy to remember, half are hard.
    double recall(int item) => item.isEven ? 0.95 : 0.6;
    final states = [for (var i = 0; i < 220; i++) fresh('$i')];
    final reviews = List.filled(220, 0);
    var worstDelay = 0;
    for (var day = 1; day <= 180; day++) {
      // About five new items a day, three sessions a day.
      final known = min(220, day * 5);
      for (var session = 0; session < 3; session++) {
        final book = PracticeBook([
          for (final state in states.take(known)) entry(state),
        ]);
        for (final picked in book.pick(
          PracticeMode.review,
          date(day),
          random,
          canSay: (_) => true,
          canWrite: (_) => true,
        )) {
          final item = int.parse(picked.state.itemId);
          if (reviews[item] > 0) {
            worstDelay = max(
              worstDelay,
              date(day).dayNumber - picked.state.dueOn.dayNumber,
            );
          }
          reviews[item]++;
          states[item] = picked.state.answered(
            isCorrect: random.nextDouble() < recall(item),
            now: on(day),
          );
        }
      }
    }
    double average(bool easy) {
      final counts = [
        for (var i = 0; i < 220; i++)
          if (i.isEven == easy) reviews[i],
      ];
      return counts.reduce((a, b) => a + b) / counts.length;
    }

    expect(reviews.every((count) => count > 0), isTrue);
    expect(average(false), greaterThan(average(true) * 1.5));
    expect(worstDelay, lessThan(30));
    // Easy ones have mostly settled into long gaps.
    final settled = [
      for (var i = 0; i < 220; i += 2)
        if (states[i].memory == Memory.strong) i,
    ];
    expect(settled.length, greaterThan(70));
    printOnFailure('easy ${average(true)}, hard ${average(false)}');
  });
}
