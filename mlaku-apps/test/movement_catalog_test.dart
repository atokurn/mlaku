import 'package:flutter_test/flutter_test.dart';

import 'package:freelancer_time_guard/models/movement_exercise.dart';
import 'package:freelancer_time_guard/services/movement_catalog.dart';

void main() {
  test('catalog covers core desk-work movement areas', () {
    const catalog = MovementCatalog();

    final areas = catalog.all().map((exercise) => exercise.area).toSet();

    expect(areas, contains(MovementArea.neck));
    expect(areas, contains(MovementArea.shoulders));
    expect(areas, contains(MovementArea.back));
    expect(areas, contains(MovementArea.eyes));
    expect(areas, contains(MovementArea.wrists));
  });

  test('filters exercises by area', () {
    const catalog = MovementCatalog();

    final eyeExercises = catalog.byArea(MovementArea.eyes);

    expect(eyeExercises, isNotEmpty);
    expect(
      eyeExercises.every((exercise) => exercise.area == MovementArea.eyes),
      isTrue,
    );
  });

  test('finds exercise by id', () {
    const catalog = MovementCatalog();

    final exercise = catalog.findById('box-breathing');

    expect(exercise, isNotNull);
    expect(exercise!.area, MovementArea.breathing);
    expect(exercise.steps, isNotEmpty);
  });
}
