import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/move_reminder_settings.dart';
import '../models/project.dart';
import '../models/work_task.dart';
import '../services/move_reminder_repository.dart';
import '../services/progress_summary_service.dart';
import '../services/project_repository.dart';
import '../services/task_repository.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  static const _summaryService = ProgressSummaryService();

  List<Project> _projects = const [];
  List<WorkTask> _tasks = const [];
  MoveReminderSettings _reminderSettings = MoveReminderSettings.defaults;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final summary = _summaryService.summarize(
      projects: _projects,
      tasks: _tasks,
      today: DateTime.now(),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ProgressHeroCard(summary: summary),
            const SizedBox(height: 16),
            _ProgressBarCard(
              title: 'Task selesai',
              value: summary.taskCompletionRatio,
              detail: '${summary.doneTasks}/${summary.totalTasks} task',
            ),
            const SizedBox(height: 12),
            _ProgressBarCard(
              title: 'Rencana hari ini',
              value: summary.todayCompletionRatio,
              detail: summary.todayTasks == 0
                  ? 'Belum ada task terjadwal hari ini'
                  : '${summary.todayDoneTasks}/${summary.todayTasks} task hari ini',
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.35,
              children: [
                _MetricTile(
                  label: 'Project aktif',
                  value: '${summary.activeProjects}',
                  detail: '${summary.totalProjects} total',
                  icon: Icons.folder_copy_outlined,
                ),
                _MetricTile(
                  label: 'Estimasi selesai',
                  value: _formatMinutes(summary.doneEstimatedMinutes),
                  detail: 'dari ${_formatMinutes(summary.estimatedMinutes)}',
                  icon: Icons.timer_outlined,
                ),
                _MetricTile(
                  label: 'Menit aktual',
                  value: _formatMinutes(summary.actualMinutes),
                  detail: 'tercatat dari task',
                  icon: Icons.av_timer,
                ),
                _MetricTile(
                  label: 'Move reminder',
                  value: _reminderSettings.enabled ? 'Aktif' : 'Mati',
                  detail: '${_reminderSettings.intervalMinutes} menit',
                  icon: Icons.notifications_active_outlined,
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
    final projects = ProjectRepository(preferences).loadProjects();
    final tasks = TaskRepository(preferences).loadTasks();
    final reminders = MoveReminderRepository(preferences).loadSettings();

    if (!mounted) return;
    setState(() {
      _projects = projects;
      _tasks = tasks;
      _reminderSettings = reminders;
    });
  }

  String _formatMinutes(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final remainder = minutes % 60;
    return remainder == 0 ? '${hours}h' : '${hours}h ${remainder}m';
  }
}

class _ProgressHeroCard extends StatelessWidget {
  const _ProgressHeroCard({required this.summary});

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.insights_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Progress kerja dan tubuh',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              summary.totalTasks == 0
                  ? 'Mulai dari project dan task. Mlaku akan merangkum progresmu di sini.'
                  : 'Kamu sudah menyelesaikan ${summary.doneTasks} dari ${summary.totalTasks} task.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBarCard extends StatelessWidget {
  const _ProgressBarCard({
    required this.title,
    required this.value,
    required this.detail,
  });

  final String title;
  final double value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Text('${(value * 100).round()}%'),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: value.clamp(0, 1),
              minHeight: 8,
              borderRadius: BorderRadius.circular(99),
            ),
            const SizedBox(height: 8),
            Text(detail),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                Text(label),
                Text(
                  detail,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
