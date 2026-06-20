import 'package:allflow/models/task.dart';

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
  String? updatedBy;
  int pulledCount;
  String postedBy;
  DateTime? deletedAt;
  DateTime createdAt;
  DateTime updatedAt;

  SharedTask copyWith({
    String? id,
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
      updatedBy: updatedBy ?? this.updatedBy,
      pulledCount: pulledCount,
      postedBy: postedBy,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
