import 'package:flutter_test/flutter_test.dart';
import 'package:freelancer_time_guard/models/work_task.dart';
import 'package:freelancer_time_guard/services/task_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('saves, loads, and filters tasks by project', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = TaskRepository(preferences);

    await repository.saveTasks(const [
      WorkTask(
        id: 't1',
        projectId: 'p1',
        title: 'Design dashboard',
        estimatedMinutes: 60,
      ),
      WorkTask(
        id: 't2',
        projectId: 'p2',
        title: 'Write copy',
        estimatedMinutes: 30,
      ),
    ]);

    final projectTasks = repository.loadTasksForProject('p1');

    expect(repository.loadTasks(), hasLength(2));
    expect(projectTasks, hasLength(1));
    expect(projectTasks.single.title, 'Design dashboard');
  });

  test('filters tasks by planned day', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = TaskRepository(preferences);
    final today = DateTime(2026, 5, 12, 9);

    await repository.saveTasks([
      WorkTask(
        id: 'today',
        title: 'Today task',
        plannedDate: today,
        estimatedMinutes: 30,
      ),
      WorkTask(
        id: 'tomorrow',
        title: 'Tomorrow task',
        plannedDate: today.add(const Duration(days: 1)),
        estimatedMinutes: 30,
      ),
      const WorkTask(
        id: 'unscheduled',
        title: 'Unscheduled task',
        estimatedMinutes: 30,
      ),
    ]);

    final tasks = repository.loadTasksForDay(today);

    expect(tasks, hasLength(1));
    expect(tasks.single.id, 'today');
  });

  test('copyWith can clear completedAt when task is reopened', () {
    final completedAt = DateTime(2026, 5, 12, 10);
    final reopened = WorkTask(
      id: 'done',
      title: 'Done task',
      estimatedMinutes: 30,
      status: WorkTaskStatus.done,
      completedAt: completedAt,
    ).copyWith(
      status: WorkTaskStatus.planned,
      clearCompletedAt: true,
    );

    expect(reopened.status, WorkTaskStatus.planned);
    expect(reopened.completedAt, isNull);
  });
}
