enum TaskStatus {
  pending,
  completed,
  overdue,
}

class Task {
  Task({
    required this.id,
    required this.userId,
    required this.title,
    required this.dueAt,
    this.courseId,
    this.courseName = '',
    this.isImportant = false,
    this.isCompleted = false,
    this.status = TaskStatus.pending,
    this.completedAt,
    this.note,
    this.sourceId,
    this.sourceText,
    this.sharedTaskId,
    this.spaceId,
    this.deletedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String userId;
  final String title;
  final String courseName;
  final String? courseId;
  final DateTime dueAt;
  final bool isImportant;
  final bool isCompleted;
  final TaskStatus status;
  final DateTime? completedAt;
  final String? note;
  final String? sourceText;
  final String? sourceId;
  final String? sharedTaskId;
  final String? spaceId;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isCollaborative => sharedTaskId?.trim().isNotEmpty ?? false;

  Task copyWith({
    String? title,
    String? courseName,
    String? courseId,
    DateTime? dueAt,
    bool? isImportant,
    bool? isCompleted,
    TaskStatus? status,
    DateTime? completedAt,
    String? note,
    String? sourceText,
    String? sourceId,
    String? sharedTaskId,
    String? spaceId,
    DateTime? deletedAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id,
      userId: userId,
      title: title ?? this.title,
      dueAt: dueAt ?? this.dueAt,
      courseId: courseId ?? this.courseId,
      courseName: courseName ?? this.courseName,
      isImportant: isImportant ?? this.isImportant,
      isCompleted: isCompleted ?? this.isCompleted,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      note: note ?? this.note,
      sourceId: sourceId ?? this.sourceId,
      sourceText: sourceText ?? this.sourceText,
      sharedTaskId: sharedTaskId ?? this.sharedTaskId,
      spaceId: spaceId ?? this.spaceId,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
