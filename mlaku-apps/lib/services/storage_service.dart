import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/work_settings.dart';
import '../models/work_task.dart';

class StorageService {
  StorageService(this._preferences);

  final SharedPreferences _preferences;

  static const _tasksKey = 'tasks';
  static const _settingsKey = 'settings';

  List<WorkTask> loadTasks() {
    final raw = _preferences.getString(_tasksKey);
    if (raw == null) return _seedTasks;

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => WorkTask.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(List<WorkTask> tasks) {
    final encoded = jsonEncode(tasks.map((task) => task.toJson()).toList());
    return _preferences.setString(_tasksKey, encoded);
  }

  WorkSettings loadSettings() {
    final raw = _preferences.getString(_settingsKey);
    if (raw == null) return WorkSettings.defaults;

    return WorkSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSettings(WorkSettings settings) {
    return _preferences.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  static final _seedTasks = <WorkTask>[
    WorkTask(
      id: 'seed-1',
      title: 'Rencanakan 3 prioritas kerja hari ini',
      estimatedMinutes: 20,
      createdAt: DateTime.now(),
    ),
    WorkTask(
      id: 'seed-2',
      title: 'Kerjakan sesi fokus pertama',
      estimatedMinutes: 50,
      createdAt: DateTime.now(),
    ),
    WorkTask(
      id: 'seed-3',
      title: 'Ambil jeda gerak 2 menit',
      estimatedMinutes: 2,
      createdAt: DateTime.now(),
    ),
  ];
}
