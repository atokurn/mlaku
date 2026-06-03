enum WorkTaskPriority { low, medium, high }

enum WorkTaskStatus { backlog, pending, planned, inProgress, blocked, done }

class WorkTask {
  const WorkTask({
    required this.id,
    required this.title,
    this.projectId,
    this.description = '',
    this.plannedDate,
    this.dueDate,
    required this.estimatedMinutes,
    this.actualMinutes = 0,
    this.priority = WorkTaskPriority.medium,
    this.status = WorkTaskStatus.pending,
    this.createdAt,
    this.updatedAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String? projectId;
  final String description;
  final DateTime? plannedDate;
  final DateTime? dueDate;
  final int estimatedMinutes;
  final int actualMinutes;
  final WorkTaskPriority priority;
  final WorkTaskStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;

  bool get isDone => status == WorkTaskStatus.done;

  WorkTask copyWith({
    String? id,
    String? title,
    String? projectId,
    String? description,
    DateTime? plannedDate,
    DateTime? dueDate,
    int? estimatedMinutes,
    int? actualMinutes,
    WorkTaskPriority? priority,
    WorkTaskStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return WorkTask(
      id: id ?? this.id,
      title: title ?? this.title,
      projectId: projectId ?? this.projectId,
      description: description ?? this.description,
      plannedDate: plannedDate ?? this.plannedDate,
      dueDate: dueDate ?? this.dueDate,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      actualMinutes: actualMinutes ?? this.actualMinutes,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'projectId': projectId,
      'description': description,
      'plannedDate': plannedDate?.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'estimatedMinutes': estimatedMinutes,
      'actualMinutes': actualMinutes,
      'priority': priority.name,
      'status': status.name,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory WorkTask.fromJson(Map<String, dynamic> json) {
    return WorkTask(
      id: json['id'] as String,
      title: json['title'] as String,
      projectId: json['projectId'] as String?,
      description: json['description'] as String? ?? '',
      plannedDate: json['plannedDate'] == null
          ? null
          : DateTime.tryParse(json['plannedDate'] as String),
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.tryParse(json['dueDate'] as String),
      estimatedMinutes: json['estimatedMinutes'] as int,
      actualMinutes: json['actualMinutes'] as int? ?? 0,
      priority: WorkTaskPriority.values.firstWhere(
        (value) => value.name == json['priority'],
        orElse: () => WorkTaskPriority.medium,
      ),
      status: WorkTaskStatus.values.firstWhere(
        (value) => value.name == json['status'],
        orElse: () => WorkTaskStatus.pending,
      ),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.tryParse(json['updatedAt'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.tryParse(json['completedAt'] as String),
    );
  }
}
