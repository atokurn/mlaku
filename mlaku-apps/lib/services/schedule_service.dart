import '../models/work_settings.dart';
import '../models/work_task.dart';

class ScheduleSummary {
  const ScheduleSummary({
    required this.totalTaskMinutes,
    required this.doneTaskMinutes,
    required this.remainingTaskMinutes,
    required this.dailyCapacityMinutes,
    required this.remainingCapacityMinutes,
    required this.loadRatio,
  });

  final int totalTaskMinutes;
  final int doneTaskMinutes;
  final int remainingTaskMinutes;
  final int dailyCapacityMinutes;
  final int remainingCapacityMinutes;
  final double loadRatio;

  bool get isOverloaded => loadRatio > 1;
}

class ScheduleService {
  const ScheduleService();

  ScheduleSummary summarize({
    required List<WorkTask> tasks,
    required WorkSettings settings,
  }) {
    final total = tasks.fold<int>(0, (sum, task) => sum + task.estimatedMinutes);
    final done = tasks
        .where((task) => task.isDone)
        .fold<int>(0, (sum, task) => sum + task.estimatedMinutes);
    final remaining = total - done;
    final capacity = settings.dailyWorkMinutes;

    return ScheduleSummary(
      totalTaskMinutes: total,
      doneTaskMinutes: done,
      remainingTaskMinutes: remaining,
      dailyCapacityMinutes: capacity,
      remainingCapacityMinutes: (capacity - remaining).clamp(0, capacity),
      loadRatio: capacity == 0 ? 0 : remaining / capacity,
    );
  }

  int nextBreakMinutes({
    required int completedFocusCycles,
    required WorkSettings settings,
  }) {
    if (completedFocusCycles > 0 &&
        completedFocusCycles % settings.cyclesBeforeLongBreak == 0) {
      return settings.longBreakMinutes;
    }
    return settings.breakMinutes;
  }
}
