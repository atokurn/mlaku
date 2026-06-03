import '../models/project.dart';
import '../models/work_task.dart';

class ProgressSummary {
  const ProgressSummary({
    required this.totalProjects,
    required this.activeProjects,
    required this.totalTasks,
    required this.doneTasks,
    required this.todayTasks,
    required this.todayDoneTasks,
    required this.estimatedMinutes,
    required this.doneEstimatedMinutes,
    required this.actualMinutes,
  });

  final int totalProjects;
  final int activeProjects;
  final int totalTasks;
  final int doneTasks;
  final int todayTasks;
  final int todayDoneTasks;
  final int estimatedMinutes;
  final int doneEstimatedMinutes;
  final int actualMinutes;

  double get taskCompletionRatio {
    if (totalTasks == 0) return 0;
    return doneTasks / totalTasks;
  }

  double get todayCompletionRatio {
    if (todayTasks == 0) return 0;
    return todayDoneTasks / todayTasks;
  }
}

class ProgressSummaryService {
  const ProgressSummaryService();

  ProgressSummary summarize({
    required List<Project> projects,
    required List<WorkTask> tasks,
    required DateTime today,
  }) {
    final day = DateTime(today.year, today.month, today.day);
    final todayTasks = tasks.where((task) {
      final plannedDate = task.plannedDate;
      if (plannedDate == null) return false;
      return DateTime(plannedDate.year, plannedDate.month, plannedDate.day) == day;
    }).toList();
    final doneTasks = tasks.where((task) => task.isDone).toList();

    return ProgressSummary(
      totalProjects: projects.length,
      activeProjects: projects.where((project) => project.isActive).length,
      totalTasks: tasks.length,
      doneTasks: doneTasks.length,
      todayTasks: todayTasks.length,
      todayDoneTasks: todayTasks.where((task) => task.isDone).length,
      estimatedMinutes:
          tasks.fold<int>(0, (sum, task) => sum + task.estimatedMinutes),
      doneEstimatedMinutes:
          doneTasks.fold<int>(0, (sum, task) => sum + task.estimatedMinutes),
      actualMinutes: tasks.fold<int>(0, (sum, task) => sum + task.actualMinutes),
    );
  }
}
