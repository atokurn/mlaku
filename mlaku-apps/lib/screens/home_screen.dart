import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/work_settings.dart';
import '../models/work_task.dart';
import '../services/schedule_service.dart';
import '../services/storage_service.dart';
import '../services/task_repository.dart';
import '../widgets/metric_card.dart';
import '../widgets/task_tile.dart';
import 'settings_screen.dart';

enum FocusMode { work, breakTime }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scheduleService = const ScheduleService();
  StorageService? _storage;
  TaskRepository? _taskRepository;
  List<WorkTask> _tasks = [];
  WorkSettings _settings = WorkSettings.defaults;
  DateTime _today = _dateOnly(DateTime.now());
  FocusMode _mode = FocusMode.work;
  Timer? _timer;
  bool _isRunning = false;
  int _secondsLeft = WorkSettings.defaults.focusMinutes * 60;
  int _completedFocusCycles = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = _scheduleService.summarize(
      tasks: _tasks,
      settings: _settings,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mlaku'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            onPressed: _openSettings,
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskSheet,
        icon: const Icon(Icons.add),
        label: const Text('Tambah task'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHero(summary),
            const SizedBox(height: 16),
            _buildTimerCard(),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 640;
                final children = [
                  MetricCard(
                    label: 'Sisa kerja',
                    value: _formatMinutes(summary.remainingTaskMinutes),
                    icon: Icons.assignment_outlined,
                  ),
                  MetricCard(
                    label: 'Kapasitas hari ini',
                    value: _formatMinutes(summary.dailyCapacityMinutes),
                    icon: Icons.calendar_today_outlined,
                    color: Colors.teal,
                  ),
                ];
                if (isWide) {
                  return Row(
                    children: children
                        .map((child) => Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: child,
                              ),
                            ))
                        .toList(),
                  );
                }
                return Column(
                  children: children
                      .map((child) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: child,
                          ))
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Rencana kerja hari ini',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            if (_tasks.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child:
                      Text('Belum ada task. Tambahkan rencana kerja pertama.'),
                ),
              )
            else
              ..._tasks.map(
                (task) => TaskTile(
                  task: task,
                  onToggle: () => _toggleTask(task),
                  onDelete: () => _deleteTask(task),
                ),
              ),
            const SizedBox(height: 96),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(ScheduleSummary summary) {
    final theme = Theme.of(context);
    final message = summary.isOverloaded
        ? 'Beban kerja melebihi jam kerja. Kurangi scope atau pindahkan task.'
        : 'Rencana kerja aman. Jaga fokus dan ambil jeda gerak tepat waktu.';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.secondary,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kerja fokus, badan tetap diajak gerak',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: summary.loadRatio.clamp(0, 1),
              minHeight: 12,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(
                summary.isOverloaded ? Colors.orangeAccent : Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Beban kerja: ${(summary.loadRatio * 100).round()}% dari kapasitas hari ini',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerCard() {
    final isWork = _mode == FocusMode.work;
    final title = isWork ? 'Mode fokus' : 'Waktunya istirahat';
    final subtitle = isWork
        ? 'Kerjakan satu task. Hindari multitasking.'
        : 'Berdiri, tarik napas, regangkan bahu, lalu lihat jauh sejenak.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(isWork ? Icons.bolt : Icons.self_improvement),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(subtitle),
            const SizedBox(height: 20),
            Center(
              child: Text(
                _formatSeconds(_secondsLeft),
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _toggleTimer,
                    icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                    label: Text(_isRunning ? 'Pause' : 'Mulai'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _resetTimer,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final storage = StorageService(preferences);
    final taskRepository = TaskRepository(preferences);
    final today = _dateOnly(DateTime.now());

    if (!mounted) return;
    setState(() {
      _storage = storage;
      _taskRepository = taskRepository;
      _today = today;
      _tasks = taskRepository.loadTasksForDay(today);
      _settings = storage.loadSettings();
      _secondsLeft = _settings.focusMinutes * 60;
    });
  }

  Future<void> _saveTasks() async {
    final repository = _taskRepository;
    if (repository == null) return;

    final allTasks = repository.loadTasks();
    final otherTasks = allTasks
        .where((task) => !_isSameDay(task.plannedDate, _today))
        .toList();
    await repository.saveTasks([...otherTasks, ..._tasks]);
  }

  Future<void> _saveSettings() async {
    await _storage?.saveSettings(_settings);
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft <= 1) {
        _completeTimerSegment();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _completeTimerSegment() {
    _timer?.cancel();
    final nextMode =
        _mode == FocusMode.work ? FocusMode.breakTime : FocusMode.work;
    if (_mode == FocusMode.work) _completedFocusCycles++;

    final nextSeconds = nextMode == FocusMode.work
        ? _settings.focusMinutes * 60
        : _scheduleService.nextBreakMinutes(
              completedFocusCycles: _completedFocusCycles,
              settings: _settings,
            ) *
            60;

    setState(() {
      _mode = nextMode;
      _secondsLeft = nextSeconds;
      _isRunning = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nextMode == FocusMode.breakTime
              ? 'Sesi fokus selesai. Ambil istirahat sekarang.'
              : 'Istirahat selesai. Siap fokus lagi?',
        ),
      ),
    );
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _mode = FocusMode.work;
      _secondsLeft = _settings.focusMinutes * 60;
    });
  }

  Future<void> _toggleTask(WorkTask task) async {
    final now = DateTime.now();
    final nextStatus =
        task.isDone ? WorkTaskStatus.planned : WorkTaskStatus.done;
    setState(() {
      _tasks = _tasks.map((item) {
        if (item.id != task.id) return item;
        return item.copyWith(
          status: nextStatus,
          updatedAt: now,
          completedAt: nextStatus == WorkTaskStatus.done ? now : null,
          clearCompletedAt: nextStatus != WorkTaskStatus.done,
        );
      }).toList();
    });
    await _saveTasks();
  }

  Future<void> _deleteTask(WorkTask task) async {
    setState(
        () => _tasks = _tasks.where((item) => item.id != task.id).toList());
    await _saveTasks();
  }

  Future<void> _showAddTaskSheet() async {
    final titleController = TextEditingController();
    final minutesController = TextEditingController(text: '50');

    final created = await showModalBottomSheet<WorkTask>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tambah pekerjaan',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Nama pekerjaan'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: minutesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Estimasi menit'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    final minutes = int.tryParse(minutesController.text) ?? 50;
                    if (title.isEmpty) return;
                    final now = DateTime.now();
                    Navigator.of(context).pop(
                      WorkTask(
                        id: now.microsecondsSinceEpoch.toString(),
                        title: title,
                        plannedDate: _today,
                        estimatedMinutes: minutes.clamp(5, 480),
                        status: WorkTaskStatus.planned,
                        createdAt: now,
                        updatedAt: now,
                      ),
                    );
                  },
                  child: const Text('Simpan'),
                ),
              ),
            ],
          ),
        );
      },
    );

    titleController.dispose();
    minutesController.dispose();

    if (created == null) return;
    setState(() => _tasks = [..._tasks, created]);
    await _saveTasks();
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SettingsScreen(
          settings: _settings,
          onChanged: (settings) {
            setState(() {
              _settings = settings;
              if (!_isRunning && _mode == FocusMode.work) {
                _secondsLeft = settings.focusMinutes * 60;
              }
            });
            _saveSettings();
          },
        ),
      ),
    );
  }

  static DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static bool _isSameDay(DateTime? left, DateTime right) {
    if (left == null) return false;
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }

  String _formatMinutes(int minutes) {
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (hours == 0) return '${rest}m';
    if (rest == 0) return '${hours}j';
    return '${hours}j ${rest}m';
  }

  String _formatSeconds(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }
}
