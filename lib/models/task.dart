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
  String title;
  String courseName;
  String? courseId;
  DateTime dueAt;
  bool isImportant;
  bool isCompleted;
  TaskStatus status;
  DateTime? completedAt;
  String? note;
  String? sourceText;
  String? sourceId;
  String? sharedTaskId;
  String? spaceId;
  DateTime? deletedAt;
  DateTime createdAt;
  DateTime updatedAt;
}
