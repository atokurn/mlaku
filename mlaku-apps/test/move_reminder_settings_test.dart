import 'package:flutter_test/flutter_test.dart';

import 'package:freelancer_time_guard/models/move_reminder_settings.dart';

void main() {
  test('serializes and deserializes move reminder settings', () {
    const settings = MoveReminderSettings(
      enabled: true,
      intervalMinutes: 30,
      workStartHour: 8,
      workEndHour: 16,
      scheduledDaysAhead: 5,
    );

    final decoded = MoveReminderSettings.fromJson(settings.toJson());

    expect(decoded.enabled, isTrue);
    expect(decoded.intervalMinutes, 30);
    expect(decoded.workStartHour, 8);
    expect(decoded.workEndHour, 16);
    expect(decoded.scheduledDaysAhead, 5);
  });
}
