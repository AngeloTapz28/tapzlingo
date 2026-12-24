import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../practice/data/drift_review_repository.dart';
import '../../profile/data/drift_learner_repository.dart';
import 'drift_achievement_repository.dart';
import 'drift_attendance_repository.dart';

/// Runs at start-up and whenever the date changes: covers missed days, and
/// starts reviews and unlocks achievements for anything finished before those
/// features existed.
final dailyUpkeepProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    final settings = await ref.read(settingsProvider.future);
    if (settings.streakProtection) {
      await ref
          .read(attendanceRepositoryProvider)
          .excuseMissedDays(ref.read(todayProvider));
    }
    await ref.read(reviewRepositoryProvider).enrol(ref.read(todayProvider));
    await ref.read(achievementRepositoryProvider).unlockEarned();
  },
);
