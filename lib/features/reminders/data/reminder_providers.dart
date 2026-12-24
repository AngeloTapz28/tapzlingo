import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../gamification/data/drift_attendance_repository.dart';
import '../../profile/data/drift_learner_repository.dart';
import '../domain/reminders.dart';
import 'local_reminder_scheduler.dart';

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => LocalReminderScheduler(),
);

/// Keeps scheduled reminders in step with the settings and with today's
/// study. Runs again whenever one of them changes.
final reminderSyncProvider = FutureProvider<void>((ref) async {
  final scheduler = ref.watch(reminderSchedulerProvider);
  if (!scheduler.isSupported) return;
  final today = ref.watch(todayProvider);
  final (isOn, minute) = await ref.watch(
    settingsProvider.selectAsync((s) => (s.reminders, s.reminderMinute)),
  );
  final studiedToday = await ref.watch(
    attendanceProvider.selectAsync((a) => a.lessonDays.contains(today)),
  );
  await scheduler.replaceAll(
    isOn
        ? planReminders(
            now: ref.read(clockProvider)(),
            minute: minute,
            studiedToday: studiedToday,
          )
        : const [],
  );
});
