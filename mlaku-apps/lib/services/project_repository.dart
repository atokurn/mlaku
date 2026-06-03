import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/project.dart';

class ProjectRepository {
  ProjectRepository(this._preferences);

  final SharedPreferences _preferences;

  static const _projectsKey = 'projects';

  List<Project> loadProjects() {
    final raw = _preferences.getString(_projectsKey);
    if (raw == null) return const [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Project.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveProjects(List<Project> projects) {
    final encoded = jsonEncode(
      projects.map((project) => project.toJson()).toList(),
    );
    return _preferences.setString(_projectsKey, encoded);
  }
}
