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
}
