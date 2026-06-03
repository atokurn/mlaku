import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:freelancer_time_guard/models/move_reminder_settings.dart';
import 'package:freelancer_time_guard/services/move_reminder_repository.dart';

void main() {
  test('returns defaults when no settings are stored', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = MoveReminderRepository(preferences);

    final settings = repository.loadSettings();

    expect(settings.enabled, MoveReminderSettings.defaults.enabled);
    expect(settings.intervalMinutes, MoveReminderSettings.defaults.intervalMinutes);
  });

  test('saves and loads move reminder settings', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = MoveReminderRepository(preferences);
    const settings = MoveReminderSettings(
      enabled: true,
      intervalMinutes: 30,
      workStartHour: 8,
      workEndHour: 18,
      scheduledDaysAhead: 3,
    );

    await repository.saveSettings(settings);

    final loaded = repository.loadSettings();
    expect(loaded.enabled, isTrue);
    expect(loaded.intervalMinutes, 30);
    expect(loaded.workStartHour, 8);
    expect(loaded.workEndHour, 18);
    expect(loaded.scheduledDaysAhead, 3);
  });
}
