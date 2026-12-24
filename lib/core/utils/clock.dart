import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_date.dart';

typedef Clock = DateTime Function();

/// Every date rule reads the time from here so tests can control it.
final clockProvider = Provider<Clock>((ref) => DateTime.now);

/// Today's date. Updates at midnight and when the app returns to the
/// foreground, so streaks and quests never show yesterday's state.
final todayProvider = NotifierProvider<TodayNotifier, LocalDate>(
  TodayNotifier.new,
);

class TodayNotifier extends Notifier<LocalDate> {
  Timer? _timer;

  @override
  LocalDate build() {
    final lifecycle = AppLifecycleListener(onResume: _refresh);
    ref.onDispose(() {
      _timer?.cancel();
      lifecycle.dispose();
    });
    _scheduleMidnight();
    return LocalDate.from(ref.watch(clockProvider)());
  }

  void _refresh() {
    state = LocalDate.from(ref.read(clockProvider)());
    _scheduleMidnight();
  }

  void _scheduleMidnight() {
    _timer?.cancel();
    final now = ref.read(clockProvider)();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    _timer = Timer(
      midnight.difference(now) + const Duration(seconds: 1),
      _refresh,
    );
  }
}
