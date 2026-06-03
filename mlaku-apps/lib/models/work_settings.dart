class WorkSettings {
  const WorkSettings({
    required this.workStartHour,
    required this.workEndHour,
    required this.focusMinutes,
    required this.breakMinutes,
    required this.longBreakMinutes,
    required this.cyclesBeforeLongBreak,
  });

  final int workStartHour;
  final int workEndHour;
  final int focusMinutes;
  final int breakMinutes;
  final int longBreakMinutes;
  final int cyclesBeforeLongBreak;

  static const defaults = WorkSettings(
    workStartHour: 9,
    workEndHour: 17,
    focusMinutes: 50,
    breakMinutes: 10,
    longBreakMinutes: 25,
    cyclesBeforeLongBreak: 4,
  );

  int get dailyWorkMinutes => (workEndHour - workStartHour).clamp(0, 24) * 60;

  WorkSettings copyWith({
    int? workStartHour,
    int? workEndHour,
    int? focusMinutes,
    int? breakMinutes,
    int? longBreakMinutes,
    int? cyclesBeforeLongBreak,
  }) {
    return WorkSettings(
      workStartHour: workStartHour ?? this.workStartHour,
      workEndHour: workEndHour ?? this.workEndHour,
      focusMinutes: focusMinutes ?? this.focusMinutes,
      breakMinutes: breakMinutes ?? this.breakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      cyclesBeforeLongBreak:
          cyclesBeforeLongBreak ?? this.cyclesBeforeLongBreak,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'workStartHour': workStartHour,
      'workEndHour': workEndHour,
      'focusMinutes': focusMinutes,
      'breakMinutes': breakMinutes,
      'longBreakMinutes': longBreakMinutes,
      'cyclesBeforeLongBreak': cyclesBeforeLongBreak,
    };
  }

  factory WorkSettings.fromJson(Map<String, dynamic> json) {
    return WorkSettings(
      workStartHour: json['workStartHour'] as int? ?? defaults.workStartHour,
      workEndHour: json['workEndHour'] as int? ?? defaults.workEndHour,
      focusMinutes: json['focusMinutes'] as int? ?? defaults.focusMinutes,
      breakMinutes: json['breakMinutes'] as int? ?? defaults.breakMinutes,
      longBreakMinutes: json['longBreakMinutes'] as int? ?? defaults.longBreakMinutes,
      cyclesBeforeLongBreak: json['cyclesBeforeLongBreak'] as int? ??
          defaults.cyclesBeforeLongBreak,
    );
  }
}
