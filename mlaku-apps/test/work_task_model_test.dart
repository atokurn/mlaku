import 'package:flutter_test/flutter_test.dart';
import 'package:freelancer_time_guard/models/work_task.dart';

void main() {
  test('decodes old minimal task json', () {
    final task = WorkTask.fromJson({
      'id': 't1',
      'title': 'Legacy task',
      'estimatedMinutes': 30,
      'status': 'pending',
    });

    expect(task.id, 't1');
    expect(task.title, 'Legacy task');
    expect(task.estimatedMinutes, 30);
    expect(task.status, WorkTaskStatus.pending);
    expect(task.priority, WorkTaskPriority.medium);
    expect(task.actualMinutes, 0);
    expect(task.description, '');
  });

  test('serializes project planning fields', () {
    final plannedDate = DateTime(2026, 5, 12);
    final dueDate = DateTime(2026, 5, 15);
    final createdAt = DateTime(2026, 5, 10);
    final updatedAt = DateTime(2026, 5, 11);
    final completedAt = DateTime(2026, 5, 12, 11);
    final task = WorkTask(
      id: 't2',
      projectId: 'p1',
      title: 'Build dashboard',
      description: 'Create first dashboard section',
      plannedDate: plannedDate,
      dueDate: dueDate,
      estimatedMinutes: 90,
      actualMinutes: 80,
      priority: WorkTaskPriority.high,
      status: WorkTaskStatus.done,
      createdAt: createdAt,
      updatedAt: updatedAt,
      completedAt: completedAt,
    );

    final decoded = WorkTask.fromJson(task.toJson());

    expect(decoded.projectId, 'p1');
    expect(decoded.description, 'Create first dashboard section');
    expect(decoded.plannedDate, plannedDate);
    expect(decoded.dueDate, dueDate);
    expect(decoded.estimatedMinutes, 90);
    expect(decoded.actualMinutes, 80);
    expect(decoded.priority, WorkTaskPriority.high);
    expect(decoded.status, WorkTaskStatus.done);
    expect(decoded.createdAt, createdAt);
    expect(decoded.updatedAt, updatedAt);
    expect(decoded.completedAt, completedAt);
  });
}
