import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../gamification/data/drift_attendance_repository.dart';
import '../../gamification/data/drift_progress_repository.dart';
import '../../learn/data/drift_curriculum_repository.dart';
import '../../profile/data/drift_learner_repository.dart';
import '../domain/dashboard.dart';

final dashboardProvider = Provider<AsyncValue<Dashboard>>((ref) {
  final profile = ref.watch(profileProvider);
  final settings = ref.watch(settingsProvider);
  final course = ref.watch(courseProvider);
  final totalXp = ref.watch(totalXpProvider);
  final activity = ref.watch(todayActivityProvider);
  final attendance = ref.watch(attendanceProvider);
  final recent = ref.watch(recentItemsProvider);

  final parts = <AsyncValue<Object?>>[
    profile, settings, course, totalXp, activity, attendance, recent, //
  ];
  for (final part in parts) {
    if (part.hasError && !part.hasValue) {
      return AsyncError(part.error!, part.stackTrace ?? StackTrace.empty);
    }
  }
  if (parts.any((part) => !part.hasValue)) return const AsyncLoading();

  return AsyncData(
    Dashboard(
      profile: profile.requireValue,
      goal: settings.requireValue.goal,
      course: course.requireValue,
      totalXp: totalXp.requireValue,
      activity: activity.requireValue,
      attendance: attendance.requireValue,
      recentItems: recent.requireValue,
      today: ref.watch(todayProvider),
    ),
  );
});

/// Reloads every source, for the "Try again" button.
void retryDashboard(WidgetRef ref) {
  ref
    ..invalidate(profileProvider)
    ..invalidate(settingsProvider)
    ..invalidate(courseProvider)
    ..invalidate(totalXpProvider)
    ..invalidate(todayActivityProvider)
    ..invalidate(attendanceProvider)
    ..invalidate(recentItemsProvider);
}
