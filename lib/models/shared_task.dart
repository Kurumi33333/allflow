import 'package:allflow/models/task.dart';

enum SharedTaskStatus {
  open('open'),
  inProgress('in_progress'),
  completed('completed');

  const SharedTaskStatus(this.value);

  final String value;

  static SharedTaskStatus fromValue(String? value) {
    return SharedTaskStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => SharedTaskStatus.open,
    );
  }
}

class SharedTask {
  SharedTask({
    required this.id,
    required this.title,
    required this.spaceId,
    this.spaceName = '',
    required this.dueAt,
    this.isImportant = false,
    this.note,
    this.sourceText,
    this.sourceVisible = true,
    required this.createdBy,
    this.assigneeId,
    this.status = SharedTaskStatus.open,
    this.updatedBy,
    this.pulledCount = 0,
    this.postedBy = '',
    this.deletedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory SharedTask.fromTask(
    Task task, {
    required String spaceId,
    required String spaceName,
    required String createdBy,
    String postedBy = '',
  }) {
    return SharedTask(
      id: '',
      title: task.title,
      spaceId: spaceId,
      spaceName: spaceName,
      dueAt: task.dueAt,
      isImportant: task.isImportant,
      note: task.note,
      sourceText: task.sourceText,
      createdBy: createdBy,
      postedBy: postedBy,
    );
  }

  final String id;
  final String title;
  final String spaceId;
  final String spaceName;
  final DateTime dueAt;
  bool isImportant;
  String? note;
  String? sourceText;
  bool sourceVisible;
  final String createdBy;
  final String? assigneeId;
  final SharedTaskStatus status;
  String? updatedBy;
  int pulledCount;
  String postedBy;
  DateTime? deletedAt;
  DateTime createdAt;
  DateTime updatedAt;

  SharedTask copyWith({
    String? id,
    String? assigneeId,
    bool clearAssignee = false,
    SharedTaskStatus? status,
    String? updatedBy,
    DateTime? deletedAt,
    DateTime? updatedAt,
  }) {
    return SharedTask(
      id: id ?? this.id,
      title: title,
      spaceId: spaceId,
      spaceName: spaceName,
      dueAt: dueAt,
      isImportant: isImportant,
      note: note,
      sourceText: sourceText,
      sourceVisible: sourceVisible,
      createdBy: createdBy,
      assigneeId: clearAssignee ? null : assigneeId ?? this.assigneeId,
      status: status ?? this.status,
      updatedBy: updatedBy ?? this.updatedBy,
      pulledCount: pulledCount,
      postedBy: postedBy,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
