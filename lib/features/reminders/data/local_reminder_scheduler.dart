import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/reminders.dart';

class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler({this.windowsId = 'Tapzlingo.Tapzlingo'});

  /// Tells Windows which app the reminders belong to. Tests use another one,
  /// so they cannot cancel a learner's reminders.
  final String windowsId;

  static const _title = 'Time for some Japanese';
  static const _body = 'A few minutes today keeps it fresh.';

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'study_reminders',
      'Study reminders',
      channelDescription: 'One reminder a day, at the time you choose',
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
    windows: WindowsNotificationDetails(),
  );

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  /// The latest change, so that two never overlap.
  Future<void> _queue = Future.value();

  @override
  bool get isSupported =>
      !kIsWeb &&
      switch (defaultTargetPlatform) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.macOS ||
        TargetPlatform.windows => true,
        // Linux can show notifications, but not at a later time.
        TargetPlatform.linux || TargetPlatform.fuchsia => false,
      };

  Future<void> _initialize() async {
    // Permission is asked for when reminders are switched on, not at start.
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_notification'),
        iOS: darwin,
        macOS: darwin,
        windows: WindowsInitializationSettings(
          appName: 'Tapzlingo',
          appUserModelId: windowsId,
          guid: '6f0c2f0e-6a52-4b0a-9f5e-3c1d7f2a9b84',
        ),
      ),
    );
  }

  @override
  Future<bool> requestPermission() async {
    await (_ready ??= _initialize());
    final granted = await switch (defaultTargetPlatform) {
      TargetPlatform.android =>
        _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission(),
      TargetPlatform.iOS =>
        _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true),
      TargetPlatform.macOS =>
        _plugin
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true),
      // Windows has no permission prompt.
      _ => Future.value(true),
    };
    return granted ?? false;
  }

  /// How many reminders the system is holding.
  Future<int> pendingCount() async =>
      (await _plugin.pendingNotificationRequests()).length;

  @override
  Future<void> replaceAll(List<DateTime> times) {
    final change = _queue.then((_) => _replaceAll(times));
    _queue = change.catchError((_) {});
    return change;
  }

  Future<void> _replaceAll(List<DateTime> times) async {
    await (_ready ??= _initialize());
    await _plugin.cancelAll();
    for (final (id, time) in times.indexed) {
      await _plugin.zonedSchedule(
        id: id,
        title: _title,
        body: _body,
        // Each local time is converted by itself, so clock changes are right.
        scheduledDate: tz.TZDateTime.from(time, tz.UTC),
        notificationDetails: _details,
        // A few minutes late is fine, and needs no special permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
