import 'package:flutter_test/flutter_test.dart';
import 'package:freelancer_time_guard/models/project.dart';
import 'package:freelancer_time_guard/services/project_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('saves and loads projects', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = ProjectRepository(preferences);
    final now = DateTime(2026, 5, 12);

    await repository.saveProjects([
      Project(
        id: 'p1',
        name: 'Sprint website',
        createdAt: now,
        updatedAt: now,
      ),
    ]);

    final projects = repository.loadProjects();

    expect(projects, hasLength(1));
    expect(projects.single.id, 'p1');
    expect(projects.single.name, 'Sprint website');
  });
}
