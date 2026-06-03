class MoveReminderSettings {
  const MoveReminderSettings({
    required this.enabled,
    required this.intervalMinutes,
    required this.workStartHour,
    required this.workEndHour,
    required this.scheduledDaysAhead,
  });

  final bool enabled;
  final int intervalMinutes;
  final int workStartHour;
  final int workEndHour;
  final int scheduledDaysAhead;

  static const defaults = MoveReminderSettings(
    enabled: false,
    intervalMinutes: 45,
    workStartHour: 9,
    workEndHour: 17,
    scheduledDaysAhead: 7,
  );

  MoveReminderSettings copyWith({
    bool? enabled,
    int? intervalMinutes,
    int? workStartHour,
    int? workEndHour,
    int? scheduledDaysAhead,
  }) {
    return MoveReminderSettings(
      enabled: enabled ?? this.enabled,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      workStartHour: workStartHour ?? this.workStartHour,
      workEndHour: workEndHour ?? this.workEndHour,
      scheduledDaysAhead: scheduledDaysAhead ?? this.scheduledDaysAhead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'intervalMinutes': intervalMinutes,
      'workStartHour': workStartHour,
      'workEndHour': workEndHour,
      'scheduledDaysAhead': scheduledDaysAhead,
    };
  }

  factory MoveReminderSettings.fromJson(Map<String, dynamic> json) {
    return MoveReminderSettings(
      enabled: json['enabled'] as bool? ?? defaults.enabled,
      intervalMinutes:
          json['intervalMinutes'] as int? ?? defaults.intervalMinutes,
      workStartHour: json['workStartHour'] as int? ?? defaults.workStartHour,
      workEndHour: json['workEndHour'] as int? ?? defaults.workEndHour,
      scheduledDaysAhead:
          json['scheduledDaysAhead'] as int? ?? defaults.scheduledDaysAhead,
    );
  }
}
