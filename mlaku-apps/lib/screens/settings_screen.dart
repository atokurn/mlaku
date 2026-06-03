import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/move_reminder_settings.dart';
import '../models/work_settings.dart';
import '../services/move_notification_service.dart';
import '../services/move_reminder_repository.dart';
import '../services/storage_service.dart';

class MlakuSettingsScreen extends StatefulWidget {
  const MlakuSettingsScreen({super.key});

  @override
  State<MlakuSettingsScreen> createState() => _MlakuSettingsScreenState();
}

class _MlakuSettingsScreenState extends State<MlakuSettingsScreen> {
  StorageService? _storageService;
  MoveReminderRepository? _moveReminderRepository;
  WorkSettings _workSettings = WorkSettings.defaults;
  MoveReminderSettings _moveSettings = MoveReminderSettings.defaults;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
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
                    Icons.tune_outlined,
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Pengaturan Mlaku',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Atur jam kerja, timer fokus, dan reminder gerak dari satu tempat.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Jam kerja',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          _buildSlider(
            label: 'Mulai kerja',
            value: _workSettings.workStartHour,
            min: 0,
            max: 23,
            suffix: ':00',
            onChanged: (value) => _saveWorkSettings(
              _workSettings.copyWith(
                workStartHour: value,
                workEndHour: _workSettings.workEndHour <= value
                    ? (value + 1).clamp(1, 24)
                    : _workSettings.workEndHour,
              ),
            ),
          ),
          _buildSlider(
            label: 'Selesai kerja',
            value: _workSettings.workEndHour,
            min: 1,
            max: 24,
            suffix: ':00',
            onChanged: (value) => _saveWorkSettings(
              _workSettings.copyWith(
                workEndHour: value,
                workStartHour: _workSettings.workStartHour >= value
                    ? (value - 1).clamp(0, 23)
                    : _workSettings.workStartHour,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Timer fokus',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          _buildSlider(
            label: 'Durasi fokus',
            value: _workSettings.focusMinutes,
            min: 15,
            max: 120,
            suffix: ' menit',
            onChanged: (value) => _saveWorkSettings(
              _workSettings.copyWith(focusMinutes: value),
            ),
          ),
          _buildSlider(
            label: 'Istirahat pendek',
            value: _workSettings.breakMinutes,
            min: 5,
            max: 30,
            suffix: ' menit',
            onChanged: (value) => _saveWorkSettings(
              _workSettings.copyWith(breakMinutes: value),
            ),
          ),
          _buildSlider(
            label: 'Istirahat panjang',
            value: _workSettings.longBreakMinutes,
            min: 10,
            max: 60,
            suffix: ' menit',
            onChanged: (value) => _saveWorkSettings(
              _workSettings.copyWith(longBreakMinutes: value),
            ),
          ),
          _buildSlider(
            label: 'Siklus sebelum istirahat panjang',
            value: _workSettings.cyclesBeforeLongBreak,
            min: 2,
            max: 8,
            suffix: ' siklus',
            onChanged: (value) => _saveWorkSettings(
              _workSettings.copyWith(cyclesBeforeLongBreak: value),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Reminder gerak',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Aktifkan reminder'),
                    subtitle: const Text(
                      'Notifikasi tetap dijadwalkan saat app ditutup.',
                    ),
                    value: _moveSettings.enabled,
                    onChanged: _saving ? null : _setMoveReminderEnabled,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final interval in const [30, 45, 60, 90])
                        ChoiceChip(
                          label: Text('$interval menit'),
                          selected: _moveSettings.intervalMinutes == interval,
                          onSelected: _saving
                              ? null
                              : (_) => _saveMoveSettings(
                                    _moveSettings.copyWith(
                                      intervalMinutes: interval,
                                      workStartHour: _workSettings.workStartHour,
                                      workEndHour: _workSettings.workEndHour,
                                    ),
                                  ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Aktif pukul ${_workSettings.workStartHour}:00-${_workSettings.workEndHour}:00',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 96),
        ],
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required int value,
    required int min,
    required int max,
    required String suffix,
    required ValueChanged<int> onChanged,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('$value$suffix'),
            Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              label: '$value$suffix',
              onChanged: _saving ? null : (next) => onChanged(next.round()),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final storageService = StorageService(preferences);
    final moveReminderRepository = MoveReminderRepository(preferences);
    if (!mounted) return;
    setState(() {
      _storageService = storageService;
      _moveReminderRepository = moveReminderRepository;
      _workSettings = storageService.loadSettings();
      _moveSettings = moveReminderRepository.loadSettings();
    });
  }

  Future<void> _saveWorkSettings(WorkSettings settings) async {
    setState(() => _saving = true);
    await _storageService?.saveSettings(settings);

    final syncedMoveSettings = _moveSettings.copyWith(
      workStartHour: settings.workStartHour,
      workEndHour: settings.workEndHour,
    );
    await _moveReminderRepository?.saveSettings(syncedMoveSettings);
    if (syncedMoveSettings.enabled) {
      await MoveNotificationService.instance.scheduleMoveReminders(
        syncedMoveSettings,
      );
    }

    if (!mounted) return;
    setState(() {
      _workSettings = settings;
      _moveSettings = syncedMoveSettings;
      _saving = false;
    });
  }

  Future<void> _setMoveReminderEnabled(bool enabled) async {
    if (enabled) {
      final granted =
          await MoveNotificationService.instance.requestAndroidPermissions();
      if (!granted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Izin notifikasi belum aktif.')),
        );
      }
    }
    await _saveMoveSettings(_moveSettings.copyWith(enabled: enabled));
  }

  Future<void> _saveMoveSettings(MoveReminderSettings settings) async {
    final syncedSettings = settings.copyWith(
      workStartHour: _workSettings.workStartHour,
      workEndHour: _workSettings.workEndHour,
    );

    setState(() => _saving = true);
    await _moveReminderRepository?.saveSettings(syncedSettings);
    if (syncedSettings.enabled) {
      await MoveNotificationService.instance.scheduleMoveReminders(
        syncedSettings,
      );
    } else {
      await MoveNotificationService.instance.cancelMoveReminders();
    }

    if (!mounted) return;
    setState(() {
      _moveSettings = syncedSettings;
      _saving = false;
    });
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final WorkSettings settings;
  final ValueChanged<WorkSettings> onChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late WorkSettings _settings = widget.settings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan jam kerja')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSlider(
            label: 'Mulai kerja',
            value: _settings.workStartHour,
            min: 0,
            max: 23,
            suffix: ':00',
            onChanged: (value) => _update(
              _settings.copyWith(
                workStartHour: value,
                workEndHour: _settings.workEndHour <= value
                    ? (value + 1).clamp(1, 24)
                    : _settings.workEndHour,
              ),
            ),
          ),
          _buildSlider(
            label: 'Selesai kerja',
            value: _settings.workEndHour,
            min: 1,
            max: 24,
            suffix: ':00',
            onChanged: (value) => _update(
              _settings.copyWith(
                workEndHour: value,
                workStartHour: _settings.workStartHour >= value
                    ? (value - 1).clamp(0, 23)
                    : _settings.workStartHour,
              ),
            ),
          ),
          _buildSlider(
            label: 'Durasi fokus',
            value: _settings.focusMinutes,
            min: 15,
            max: 120,
            suffix: ' menit',
            onChanged: (value) => _update(_settings.copyWith(focusMinutes: value)),
          ),
          _buildSlider(
            label: 'Istirahat pendek',
            value: _settings.breakMinutes,
            min: 5,
            max: 30,
            suffix: ' menit',
            onChanged: (value) => _update(_settings.copyWith(breakMinutes: value)),
          ),
          _buildSlider(
            label: 'Istirahat panjang',
            value: _settings.longBreakMinutes,
            min: 10,
            max: 60,
            suffix: ' menit',
            onChanged: (value) => _update(_settings.copyWith(longBreakMinutes: value)),
          ),
          _buildSlider(
            label: 'Siklus sebelum istirahat panjang',
            value: _settings.cyclesBeforeLongBreak,
            min: 2,
            max: 8,
            suffix: ' siklus',
            onChanged: (value) => _update(
              _settings.copyWith(cyclesBeforeLongBreak: value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required int value,
    required int min,
    required int max,
    required String suffix,
    required ValueChanged<int> onChanged,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('$value$suffix'),
            Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              label: '$value$suffix',
              onChanged: (next) => onChanged(next.round()),
            ),
          ],
        ),
      ),
    );
  }

  void _update(WorkSettings settings) {
    setState(() => _settings = settings);
    widget.onChanged(settings);
  }
}
