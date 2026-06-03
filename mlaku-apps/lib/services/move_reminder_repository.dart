import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/move_reminder_settings.dart';

class MoveReminderRepository {
  const MoveReminderRepository(this._preferences);

  static const _settingsKey = 'move_reminder_settings';

  final SharedPreferences _preferences;

  MoveReminderSettings loadSettings() {
    final raw = _preferences.getString(_settingsKey);
    if (raw == null) return MoveReminderSettings.defaults;

    try {
      return MoveReminderSettings.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } on FormatException {
      return MoveReminderSettings.defaults;
    } on TypeError {
      return MoveReminderSettings.defaults;
    }
  }

  Future<void> saveSettings(MoveReminderSettings settings) async {
    await _preferences.setString(_settingsKey, jsonEncode(settings.toJson()));
  }
}
