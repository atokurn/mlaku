import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/move_reminder_settings.dart';
import '../models/movement_exercise.dart';
import '../services/movement_catalog.dart';
import '../services/move_notification_service.dart';
import '../services/move_reminder_repository.dart';

class MoveScreen extends StatefulWidget {
  const MoveScreen({super.key});

  @override
  State<MoveScreen> createState() => _MoveScreenState();
}

class _MoveScreenState extends State<MoveScreen> {
  static const _catalog = MovementCatalog();

  MovementArea? _selectedArea;
  MoveReminderRepository? _reminderRepository;
  MoveReminderSettings _reminderSettings = MoveReminderSettings.defaults;
  bool _savingReminder = false;

  @override
  void initState() {
    super.initState();
    _loadReminderSettings();
  }

  @override
  Widget build(BuildContext context) {
    final exercises = _selectedArea == null
        ? _catalog.all()
        : _catalog.byArea(_selectedArea!);

    return Scaffold(
      appBar: AppBar(title: const Text('Move')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _MoveHeroCard(),
          const SizedBox(height: 16),
          _ReminderCard(
            settings: _reminderSettings,
            saving: _savingReminder,
            onEnabledChanged: _setReminderEnabled,
            onIntervalChanged: _setReminderInterval,
            onTestReminder: _showTestReminder,
          ),
          const SizedBox(height: 16),
          Text(
            'Area tubuh',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Semua'),
                    selected: _selectedArea == null,
                    onSelected: (_) => setState(() => _selectedArea = null),
                  ),
                ),
                ...MovementArea.values.map(
                  (area) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_areaLabel(area)),
                      selected: _selectedArea == area,
                      onSelected: (_) => setState(() => _selectedArea = area),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...exercises.map(
            (exercise) => _ExerciseCard(
              exercise: exercise,
              onTap: () => _openExercise(exercise),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadReminderSettings() async {
    final preferences = await SharedPreferences.getInstance();
    final repository = MoveReminderRepository(preferences);
    setState(() {
      _reminderRepository = repository;
      _reminderSettings = repository.loadSettings();
    });
  }

  Future<void> _setReminderEnabled(bool enabled) async {
    if (enabled) {
      final granted =
          await MoveNotificationService.instance.requestAndroidPermissions();
      if (!granted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Izin notifikasi belum aktif di Android.'),
          ),
        );
      }
    }
    await _saveReminderSettings(_reminderSettings.copyWith(enabled: enabled));
  }

  Future<void> _setReminderInterval(int intervalMinutes) async {
    await _saveReminderSettings(
      _reminderSettings.copyWith(intervalMinutes: intervalMinutes),
    );
  }

  Future<void> _saveReminderSettings(MoveReminderSettings settings) async {
    final repository = _reminderRepository;
    if (repository == null) return;

    setState(() => _savingReminder = true);
    await repository.saveSettings(settings);
    if (settings.enabled) {
      await MoveNotificationService.instance.scheduleMoveReminders(settings);
    } else {
      await MoveNotificationService.instance.cancelMoveReminders();
    }
    if (!mounted) return;
    setState(() {
      _reminderSettings = settings;
      _savingReminder = false;
    });
  }

  Future<void> _showTestReminder() async {
    await MoveNotificationService.instance.requestAndroidPermissions();
    await MoveNotificationService.instance.showTestReminder();
  }

  String _areaLabel(MovementArea area) {
    return MovementExercise(
      id: '',
      title: '',
      area: area,
      durationSeconds: 0,
      summary: '',
      steps: const [],
    ).areaLabel;
  }

  void _openExercise(MovementExercise exercise) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => MovementExerciseScreen(exercise: exercise),
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.settings,
    required this.saving,
    required this.onEnabledChanged,
    required this.onIntervalChanged,
    required this.onTestReminder,
  });

  final MoveReminderSettings settings;
  final bool saving;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<int> onIntervalChanged;
  final VoidCallback onTestReminder;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Reminder gerak'),
              subtitle: Text(
                settings.enabled
                    ? 'Aktif setiap ${settings.intervalMinutes} menit, pukul ${settings.workStartHour}:00-${settings.workEndHour}:00'
                    : 'Jadwalkan notifikasi gerak saat app ditutup.',
              ),
              value: settings.enabled,
              onChanged: saving ? null : onEnabledChanged,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final interval in const [30, 45, 60, 90])
                  ChoiceChip(
                    label: Text('$interval menit'),
                    selected: settings.intervalMinutes == interval,
                    onSelected: saving
                        ? null
                        : (_) => onIntervalChanged(interval),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: saving ? null : onTestReminder,
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Coba notifikasi'),
            ),
          ],
        ),
      ),
    );
  }
}

class MovementExerciseScreen extends StatelessWidget {
  const MovementExerciseScreen({super.key, required this.exercise});

  final MovementExercise exercise;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(exercise.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _iconForArea(exercise.area),
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    exercise.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(exercise.summary),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(label: Text(exercise.areaLabel)),
                      Chip(label: Text('${exercise.durationMinutes} menit')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Langkah',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          ...exercise.steps.indexed.map(
            (entry) => Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${entry.$1 + 1}')),
                title: Text(entry.$2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoveHeroCard extends StatelessWidget {
  const _MoveHeroCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.self_improvement_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Gerak singkat saat kerja',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pilih gerakan ringan untuk leher, bahu, punggung, mata, pergelangan, kaki, atau napas.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.exercise, required this.onTap});

  final MovementExercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                _iconForArea(exercise.area),
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(exercise.summary),
                    const SizedBox(height: 8),
                    Text(
                      '${exercise.areaLabel} · ${exercise.durationMinutes} menit',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _iconForArea(MovementArea area) {
  return switch (area) {
    MovementArea.neck => Icons.accessibility_new,
    MovementArea.shoulders => Icons.expand,
    MovementArea.back => Icons.event_seat_outlined,
    MovementArea.eyes => Icons.visibility_outlined,
    MovementArea.wrists => Icons.back_hand_outlined,
    MovementArea.legs => Icons.directions_walk,
    MovementArea.breathing => Icons.air,
  };
}
