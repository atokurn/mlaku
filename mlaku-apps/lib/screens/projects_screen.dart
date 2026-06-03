import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/project.dart';
import '../models/work_task.dart';
import '../services/project_repository.dart';
import '../services/task_repository.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  ProjectRepository? _projectRepository;
  TaskRepository? _taskRepository;
  List<Project> _projects = [];
  List<WorkTask> _tasks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Projects')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddProjectSheet,
        icon: const Icon(Icons.add),
        label: const Text('Tambah project'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Rencanakan kerjaan yang perlu diselesaikan, bukan cuma dicatat.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          if (_projects.isEmpty)
            const _EmptyProjectsCard()
          else
            ..._projects.map(
              (project) => _ProjectCard(
                project: project,
                taskCount: _projectTasks(project).length,
                doneTaskCount:
                    _projectTasks(project).where((task) => task.isDone).length,
                onTap: () => _openProject(project),
              ),
            ),
          const SizedBox(height: 96),
        ],
      ),
    );
  }

  List<WorkTask> _projectTasks(Project project) {
    return _tasks.where((task) => task.projectId == project.id).toList();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final projectRepository = ProjectRepository(preferences);
    final taskRepository = TaskRepository(preferences);

    setState(() {
      _projectRepository = projectRepository;
      _taskRepository = taskRepository;
      _projects = projectRepository.loadProjects();
      _tasks = taskRepository.loadTasks();
    });
  }

  Future<void> _showAddProjectSheet() async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();

    final created = await showModalBottomSheet<Project>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Project baru',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Nama project'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                minLines: 2,
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isEmpty) return;
                    final now = DateTime.now();
                    Navigator.of(context).pop(
                      Project(
                        id: now.microsecondsSinceEpoch.toString(),
                        name: name,
                        description: descriptionController.text.trim(),
                        createdAt: now,
                        updatedAt: now,
                      ),
                    );
                  },
                  child: const Text('Simpan project'),
                ),
              ),
            ],
          ),
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();

    if (created == null) return;
    final nextProjects = [..._projects, created];
    setState(() => _projects = nextProjects);
    await _projectRepository?.saveProjects(nextProjects);
  }

  Future<void> _openProject(Project project) async {
    final taskRepository = _taskRepository;
    if (taskRepository == null) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ProjectDetailScreen(
          project: project,
          taskRepository: taskRepository,
        ),
      ),
    );
    await _load();
  }
}

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({
    super.key,
    required this.project,
    required this.taskRepository,
  });

  final Project project;
  final TaskRepository taskRepository;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  List<WorkTask> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;

    return Scaffold(
      appBar: AppBar(title: Text(project.name)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskSheet,
        icon: const Icon(Icons.add_task),
        label: const Text('Tambah task'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  if (project.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(project.description),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    '${_tasks.where((task) => task.isDone).length}/${_tasks.length} task selesai',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Task project',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          if (_tasks.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada task. Pecah project ini jadi langkah kecil.',
                ),
              ),
            )
          else
            ..._tasks.map(
              (task) => Card(
                child: CheckboxListTile(
                  value: task.isDone,
                  title: Text(task.title),
                  subtitle: Text('${task.estimatedMinutes} menit'),
                  onChanged: (_) => _toggleTask(task),
                ),
              ),
            ),
          const SizedBox(height: 96),
        ],
      ),
    );
  }

  void _loadTasks() {
    setState(() {
      _tasks = widget.taskRepository.loadTasksForProject(widget.project.id);
    });
  }

  Future<void> _saveTasks(List<WorkTask> projectTasks) async {
    final allTasks = widget.taskRepository.loadTasks();
    final otherTasks =
        allTasks.where((task) => task.projectId != widget.project.id).toList();
    await widget.taskRepository.saveTasks([...otherTasks, ...projectTasks]);
  }

  Future<void> _showAddTaskSheet() async {
    final titleController = TextEditingController();
    final minutesController = TextEditingController(text: '50');

    final created = await showModalBottomSheet<WorkTask>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Task baru',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Nama task'),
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
                        projectId: widget.project.id,
                        title: title,
                        plannedDate: DateTime(now.year, now.month, now.day),
                        estimatedMinutes: minutes.clamp(5, 480),
                        status: WorkTaskStatus.planned,
                        createdAt: now,
                        updatedAt: now,
                      ),
                    );
                  },
                  child: const Text('Simpan task'),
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
    final nextTasks = [..._tasks, created];
    setState(() => _tasks = nextTasks);
    await _saveTasks(nextTasks);
  }

  Future<void> _toggleTask(WorkTask task) async {
    final now = DateTime.now();
    final nextStatus =
        task.isDone ? WorkTaskStatus.planned : WorkTaskStatus.done;
    final nextTasks = _tasks
        .map(
          (item) => item.id == task.id
              ? item.copyWith(
                  status: nextStatus,
                  updatedAt: now,
                  completedAt: nextStatus == WorkTaskStatus.done ? now : null,
                  clearCompletedAt: nextStatus != WorkTaskStatus.done,
                )
              : item,
        )
        .toList();

    setState(() => _tasks = nextTasks);
    await _saveTasks(nextTasks);
  }
}

class _EmptyProjectsCard extends StatelessWidget {
  const _EmptyProjectsCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.folder_copy_outlined, size: 36),
            SizedBox(height: 16),
            Text(
              'Belum ada project',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 8),
            Text(
              'Buat project pertama, lalu pecah jadi task yang bisa dikerjakan hari ini atau besok.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.project,
    required this.taskCount,
    required this.doneTaskCount,
    required this.onTap,
  });

  final Project project;
  final int taskCount;
  final int doneTaskCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Color(project.color),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      project.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              if (project.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(project.description),
              ],
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: taskCount == 0 ? 0 : doneTaskCount / taskCount,
                minHeight: 8,
                borderRadius: BorderRadius.circular(99),
              ),
              const SizedBox(height: 8),
              Text(
                taskCount == 0
                    ? 'Belum ada task'
                    : '$doneTaskCount/$taskCount task selesai',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
