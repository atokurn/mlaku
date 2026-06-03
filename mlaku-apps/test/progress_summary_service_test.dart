import 'package:flutter_test/flutter_test.dart';

import 'package:freelancer_time_guard/models/project.dart';
import 'package:freelancer_time_guard/models/work_task.dart';
import 'package:freelancer_time_guard/services/progress_summary_service.dart';

void main() {
  test('summarizes project and task progress', () {
    const service = ProgressSummaryService();
    final today = DateTime(2026, 5, 12, 10);
    final projects = [
      Project(
        id: 'p1',
        name: 'Active project',
        createdAt: today,
        updatedAt: today,
      ),
      Project(
        id: 'p2',
        name: 'Paused project',
        status: ProjectStatus.paused,
        createdAt: today,
        updatedAt: today,
      ),
    ];
    final tasks = [
      WorkTask(
        id: 't1',
        title: 'Done today',
        estimatedMinutes: 40,
        actualMinutes: 35,
        plannedDate: today,
        status: WorkTaskStatus.done,
      ),
      WorkTask(
        id: 't2',
        title: 'Planned today',
        estimatedMinutes: 20,
        plannedDate: today,
        status: WorkTaskStatus.planned,
      ),
      WorkTask(
        id: 't3',
        title: 'Later',
        estimatedMinutes: 60,
        plannedDate: today.add(const Duration(days: 1)),
        status: WorkTaskStatus.done,
      ),
    ];

    final summary = service.summarize(
      projects: projects,
      tasks: tasks,
      today: today,
    );

    expect(summary.totalProjects, 2);
    expect(summary.activeProjects, 1);
    expect(summary.totalTasks, 3);
    expect(summary.doneTasks, 2);
    expect(summary.todayTasks, 2);
    expect(summary.todayDoneTasks, 1);
    expect(summary.estimatedMinutes, 120);
    expect(summary.doneEstimatedMinutes, 100);
    expect(summary.actualMinutes, 35);
    expect(summary.taskCompletionRatio, closeTo(2 / 3, 0.001));
    expect(summary.todayCompletionRatio, 0.5);
  });

  test('handles empty progress without division by zero', () {
    const service = ProgressSummaryService();

    final summary = service.summarize(
      projects: const [],
      tasks: const [],
      today: DateTime(2026, 5, 12),
    );

    expect(summary.taskCompletionRatio, 0);
    expect(summary.todayCompletionRatio, 0);
  });
}
