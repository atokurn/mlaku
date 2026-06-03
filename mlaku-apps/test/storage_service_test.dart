import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:freelancer_time_guard/models/work_settings.dart';
import 'package:freelancer_time_guard/services/storage_service.dart';

void main() {
  test('saves and loads work settings', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final storage = StorageService(preferences);
    const settings = WorkSettings(
      workStartHour: 7,
      workEndHour: 15,
      focusMinutes: 40,
      breakMinutes: 8,
      longBreakMinutes: 20,
      cyclesBeforeLongBreak: 3,
    );

    await storage.saveSettings(settings);

    final loaded = storage.loadSettings();
    expect(loaded.workStartHour, 7);
    expect(loaded.workEndHour, 15);
    expect(loaded.focusMinutes, 40);
    expect(loaded.breakMinutes, 8);
    expect(loaded.longBreakMinutes, 20);
    expect(loaded.cyclesBeforeLongBreak, 3);
  });
}
