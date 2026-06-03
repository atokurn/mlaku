import '../models/movement_exercise.dart';

class MovementCatalog {
  const MovementCatalog();

  List<MovementExercise> all() {
    return _exercises;
  }

  List<MovementExercise> byArea(MovementArea area) {
    return _exercises.where((exercise) => exercise.area == area).toList();
  }

  MovementExercise? findById(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }
}

const _exercises = <MovementExercise>[
  MovementExercise(
    id: 'neck-reset',
    title: 'Neck Reset',
    area: MovementArea.neck,
    durationSeconds: 60,
    summary: 'Lepaskan tegang leher setelah menatap layar lama.',
    steps: [
      'Duduk tegak dan turunkan bahu.',
      'Miringkan kepala ke kanan selama 15 detik.',
      'Miringkan kepala ke kiri selama 15 detik.',
      'Tundukkan dagu perlahan, lalu kembali netral.',
    ],
  ),
  MovementExercise(
    id: 'shoulder-rolls',
    title: 'Shoulder Rolls',
    area: MovementArea.shoulders,
    durationSeconds: 45,
    summary: 'Gerakkan bahu untuk mengurangi kaku area atas.',
    steps: [
      'Tarik napas sambil mengangkat bahu.',
      'Putar bahu ke belakang 8 kali.',
      'Putar bahu ke depan 8 kali.',
      'Akhiri dengan bahu rileks menjauh dari telinga.',
    ],
  ),
  MovementExercise(
    id: 'seated-back-extension',
    title: 'Seated Back Extension',
    area: MovementArea.back,
    durationSeconds: 75,
    summary: 'Buka dada dan punggung setelah duduk membungkuk.',
    steps: [
      'Duduk di tepi kursi dengan telapak kaki menapak.',
      'Letakkan kedua tangan di pinggang belakang.',
      'Dorong dada ke depan perlahan selama 10 detik.',
      'Ulangi 4 kali tanpa menahan napas.',
    ],
  ),
  MovementExercise(
    id: 'twenty-twenty-twenty',
    title: '20-20-20 Eye Break',
    area: MovementArea.eyes,
    durationSeconds: 20,
    summary: 'Istirahatkan mata dari layar dengan aturan 20 detik.',
    steps: [
      'Alihkan pandangan dari layar.',
      'Lihat objek jauh sekitar 6 meter.',
      'Berkedip perlahan beberapa kali.',
      'Jaga rahang dan bahu tetap rileks.',
    ],
  ),
  MovementExercise(
    id: 'wrist-mobility',
    title: 'Wrist Mobility',
    area: MovementArea.wrists,
    durationSeconds: 60,
    summary: 'Ringankan pergelangan setelah mengetik atau memakai mouse.',
    steps: [
      'Luruskan tangan ke depan.',
      'Tekuk telapak ke atas dan tahan 10 detik.',
      'Tekuk telapak ke bawah dan tahan 10 detik.',
      'Putar pergelangan perlahan 8 kali per arah.',
    ],
  ),
  MovementExercise(
    id: 'chair-stand',
    title: 'Chair Stand',
    area: MovementArea.legs,
    durationSeconds: 90,
    summary: 'Aktifkan kaki dan pinggul tanpa meninggalkan meja kerja.',
    steps: [
      'Duduk tegak di kursi stabil.',
      'Berdiri tanpa menggunakan tangan jika mampu.',
      'Duduk kembali perlahan.',
      'Ulangi 8 sampai 10 kali dengan ritme nyaman.',
    ],
  ),
  MovementExercise(
    id: 'box-breathing',
    title: 'Box Breathing',
    area: MovementArea.breathing,
    durationSeconds: 120,
    summary: 'Turunkan ketegangan mental sebelum lanjut fokus.',
    steps: [
      'Tarik napas 4 hitungan.',
      'Tahan 4 hitungan.',
      'Buang napas 4 hitungan.',
      'Tahan 4 hitungan dan ulangi 4 siklus.',
    ],
  ),
];
