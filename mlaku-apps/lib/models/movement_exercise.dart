enum MovementArea {
  neck,
  shoulders,
  back,
  eyes,
  wrists,
  legs,
  breathing,
}

class MovementExercise {
  const MovementExercise({
    required this.id,
    required this.title,
    required this.area,
    required this.durationSeconds,
    required this.summary,
    required this.steps,
  });

  final String id;
  final String title;
  final MovementArea area;
  final int durationSeconds;
  final String summary;
  final List<String> steps;

  String get areaLabel {
    return switch (area) {
      MovementArea.neck => 'Leher',
      MovementArea.shoulders => 'Bahu',
      MovementArea.back => 'Punggung',
      MovementArea.eyes => 'Mata',
      MovementArea.wrists => 'Pergelangan',
      MovementArea.legs => 'Kaki',
      MovementArea.breathing => 'Napas',
    };
  }

  int get durationMinutes => (durationSeconds / 60).ceil();
}
