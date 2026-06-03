import 'package:flutter_test/flutter_test.dart';
import 'package:freelancer_time_guard/models/work_settings.dart';
import 'package:freelancer_time_guard/models/work_task.dart';
import 'package:freelancer_time_guard/services/schedule_service.dart';

void main() {
  group('ScheduleService', () {
    test('summarizes task load against daily capacity', () {
      const service = ScheduleService();
      const settings = WorkSettings(
        workStartHour: 9,
        workEndHour: 17,
        focusMinutes: 50,
        breakMinutes: 10,
        longBreakMinutes: 25,
        cyclesBeforeLongBreak: 4,
      );

      final summary = service.summarize(
        settings: settings,
        tasks: const [
          WorkTask(id: '1', title: 'A', estimatedMinutes: 120),
          WorkTask(
            id: '2',
            title: 'B',
            estimatedMinutes: 60,
            status: WorkTaskStatus.done,
          ),
        ],
      );

      expect(summary.totalTaskMinutes, 180);
      expect(summary.doneTaskMinutes, 60);
      expect(summary.remainingTaskMinutes, 120);
      expect(summary.dailyCapacityMinutes, 480);
      expect(summary.isOverloaded, isFalse);
    });

    test('uses long break after configured focus cycles', () {
      const service = ScheduleService();
      const settings = WorkSettings.defaults;

      expect(
        service.nextBreakMinutes(completedFocusCycles: 3, settings: settings),
        settings.breakMinutes,
      );
      expect(
        service.nextBreakMinutes(completedFocusCycles: 4, settings: settings),
        settings.longBreakMinutes,
      );
    });
  });
}
