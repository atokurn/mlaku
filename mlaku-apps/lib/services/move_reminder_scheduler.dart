import '../models/move_reminder_settings.dart';

class MoveReminderScheduler {
  const MoveReminderScheduler();

  List<DateTime> nextReminderTimes({
    required MoveReminderSettings settings,
    required DateTime now,
    int maxCount = 64,
  }) {
    if (!settings.enabled ||
        settings.intervalMinutes <= 0 ||
        settings.workStartHour >= settings.workEndHour ||
        settings.scheduledDaysAhead <= 0) {
      return const [];
    }

    final reminders = <DateTime>[];
    for (var dayOffset = 0;
        dayOffset < settings.scheduledDaysAhead && reminders.length < maxCount;
        dayOffset += 1) {
      final day = DateTime(now.year, now.month, now.day + dayOffset);
      var reminderTime = DateTime(
        day.year,
        day.month,
        day.day,
        settings.workStartHour,
      );
      final endTime = DateTime(
        day.year,
        day.month,
        day.day,
        settings.workEndHour,
      );

      while (reminderTime.isBefore(endTime) && reminders.length < maxCount) {
        if (reminderTime.isAfter(now)) {
          reminders.add(reminderTime);
        }
        reminderTime = reminderTime.add(Duration(minutes: settings.intervalMinutes));
      }
    }
    return reminders;
  }
}
