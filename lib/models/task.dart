import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/models/task_checklist_item.dart';

const _copyWithUnset = Object();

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
    this.recurrenceRule,
    this.recurrenceSourceTaskId,
    this.checklistItems = const [],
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
  final TaskRecurrenceRule? recurrenceRule;
  final String? recurrenceSourceTaskId;
  final List<TaskChecklistItem> checklistItems;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isCollaborative => sharedTaskId?.trim().isNotEmpty ?? false;
  int get checklistCompletedCount =>
      checklistItems.where((item) => item.isCompleted).length;
  int get checklistTotalCount => checklistItems.length;

  Task copyWith({
    String? title,
    String? courseName,
    String? courseId,
    DateTime? dueAt,
    bool? isImportant,
    bool? isCompleted,
    TaskStatus? status,
    Object? completedAt = _copyWithUnset,
    String? note,
    String? sourceText,
    String? sourceId,
    String? sharedTaskId,
    String? spaceId,
    Object? recurrenceRule = _copyWithUnset,
    Object? recurrenceSourceTaskId = _copyWithUnset,
    List<TaskChecklistItem>? checklistItems,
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
      completedAt: completedAt == _copyWithUnset
          ? this.completedAt
          : completedAt as DateTime?,
      note: note ?? this.note,
      sourceId: sourceId ?? this.sourceId,
      sourceText: sourceText ?? this.sourceText,
      sharedTaskId: sharedTaskId ?? this.sharedTaskId,
      spaceId: spaceId ?? this.spaceId,
      recurrenceRule: recurrenceRule == _copyWithUnset
          ? this.recurrenceRule
          : recurrenceRule as TaskRecurrenceRule?,
      recurrenceSourceTaskId: recurrenceSourceTaskId == _copyWithUnset
          ? this.recurrenceSourceTaskId
          : recurrenceSourceTaskId as String?,
      checklistItems: checklistItems ?? this.checklistItems,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
