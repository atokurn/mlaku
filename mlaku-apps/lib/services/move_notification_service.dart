import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/move_reminder_settings.dart';
import 'move_reminder_scheduler.dart';

class MoveNotificationService {
  MoveNotificationService._();

  static final instance = MoveNotificationService._();

  static const _channelId = 'move_reminders';
  static const _channelName = 'Move reminders';
  static const _notificationBaseId = 2000;
  static const _scheduledNotificationSlots = 64;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final MoveReminderScheduler _scheduler = const MoveReminderScheduler();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    try {
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
    } on Object {
      // Keep tz.local fallback if the platform timezone cannot be resolved.
    }

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _plugin.initialize(settings: initializationSettings);
    _initialized = true;
  }

  Future<bool> requestAndroidPermissions() async {
    await initialize();
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;

    final notificationsGranted =
        await androidPlugin.requestNotificationsPermission() ?? false;
    await androidPlugin.requestExactAlarmsPermission();
    return notificationsGranted;
  }

  Future<void> scheduleMoveReminders(MoveReminderSettings settings) async {
    await initialize();
    await cancelMoveReminders();
    if (!settings.enabled) return;

    final reminders = _scheduler.nextReminderTimes(
      settings: settings,
      now: DateTime.now(),
      maxCount: _scheduledNotificationSlots,
    );

    for (final (index, reminderTime) in reminders.indexed) {
      await _scheduleReminder(
        id: _notificationBaseId + index,
        scheduledAt: reminderTime,
        exact: true,
      );
    }
  }

  Future<void> cancelMoveReminders() async {
    await initialize();
    for (var index = 0; index < _scheduledNotificationSlots; index += 1) {
      await _plugin.cancel(id: _notificationBaseId + index);
    }
  }

  Future<void> showTestReminder() async {
    await initialize();
    await _plugin.show(
      id: _notificationBaseId - 1,
      title: 'Saatnya bergerak',
      body: 'Coba satu gerakan ringan sebelum lanjut fokus.',
      notificationDetails: _notificationDetails(),
      payload: 'move-test',
    );
  }

  Future<void> _scheduleReminder({
    required int id,
    required DateTime scheduledAt,
    required bool exact,
  }) async {
    final scheduleMode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: 'Saatnya bergerak',
        body: 'Ambil jeda 1-2 menit untuk leher, bahu, mata, atau punggung.',
        scheduledDate: tz.TZDateTime.from(scheduledAt, tz.local),
        notificationDetails: _notificationDetails(),
        androidScheduleMode: scheduleMode,
        payload: 'move-reminder',
      );
    } on Object {
      if (exact) {
        await _scheduleReminder(id: id, scheduledAt: scheduledAt, exact: false);
      }
    }
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Reminders to take movement breaks while working.',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
  }
}
