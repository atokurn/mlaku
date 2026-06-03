import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/work_task.dart';

class TaskRepository {
  TaskRepository(this._preferences);

  final SharedPreferences _preferences;

  static const _tasksKey = 'tasks_v2';

  List<WorkTask> loadTasks() {
    final raw = _preferences.getString(_tasksKey);
    if (raw == null) return const [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => WorkTask.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(List<WorkTask> tasks) {
    final encoded = jsonEncode(tasks.map((task) => task.toJson()).toList());
    return _preferences.setString(_tasksKey, encoded);
  }

  List<WorkTask> loadTasksForProject(String projectId) {
    return loadTasks().where((task) => task.projectId == projectId).toList();
  }

  List<WorkTask> loadTasksForDay(DateTime day) {
    return loadTasks().where((task) {
      final plannedDate = task.plannedDate;
      if (plannedDate == null) return false;
      return plannedDate.year == day.year &&
          plannedDate.month == day.month &&
          plannedDate.day == day.day;
    }).toList();
  }
}
