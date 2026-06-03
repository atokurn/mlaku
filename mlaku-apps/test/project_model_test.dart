import 'package:flutter_test/flutter_test.dart';
import 'package:freelancer_time_guard/models/project.dart';

void main() {
  test('serializes and deserializes project', () {
    final createdAt = DateTime(2026, 5, 12);
    final updatedAt = DateTime(2026, 5, 13);
    final dueDate = DateTime(2026, 5, 20);
    final project = Project(
      id: 'p1',
      name: 'Website redesign',
      description: 'Landing page refresh',
      color: 0xFF4CAF50,
      status: ProjectStatus.active,
      dueDate: dueDate,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );

    final decoded = Project.fromJson(project.toJson());

    expect(decoded.id, 'p1');
    expect(decoded.name, 'Website redesign');
    expect(decoded.description, 'Landing page refresh');
    expect(decoded.color, 0xFF4CAF50);
    expect(decoded.status, ProjectStatus.active);
    expect(decoded.dueDate, dueDate);
    expect(decoded.createdAt, createdAt);
    expect(decoded.updatedAt, updatedAt);
  });
}
