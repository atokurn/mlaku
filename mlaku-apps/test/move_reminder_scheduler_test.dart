import 'package:flutter_test/flutter_test.dart';

import 'package:freelancer_time_guard/models/move_reminder_settings.dart';
import 'package:freelancer_time_guard/services/move_reminder_scheduler.dart';

void main() {
  test('returns no reminders when disabled', () {
    const scheduler = MoveReminderScheduler();

    final reminders = scheduler.nextReminderTimes(
      settings: MoveReminderSettings.defaults,
      now: DateTime(2026, 5, 12, 9),
    );

    expect(reminders, isEmpty);
  });

  test('schedules reminders inside work hours after now', () {
    const scheduler = MoveReminderScheduler();
    final reminders = scheduler.nextReminderTimes(
      settings: MoveReminderSettings.defaults.copyWith(
        enabled: true,
        intervalMinutes: 60,
        workStartHour: 9,
        workEndHour: 12,
        scheduledDaysAhead: 1,
      ),
      now: DateTime(2026, 5, 12, 9, 30),
    );

    expect(reminders, [
      DateTime(2026, 5, 12, 10),
      DateTime(2026, 5, 12, 11),
    ]);
  });

  test('continues reminders on following days', () {
    const scheduler = MoveReminderScheduler();
    final reminders = scheduler.nextReminderTimes(
      settings: MoveReminderSettings.defaults.copyWith(
        enabled: true,
        intervalMinutes: 120,
        workStartHour: 9,
        workEndHour: 13,
        scheduledDaysAhead: 2,
      ),
      now: DateTime(2026, 5, 12, 12, 30),
    );

    expect(reminders, [
      DateTime(2026, 5, 13, 9),
      DateTime(2026, 5, 13, 11),
    ]);
  });
}
