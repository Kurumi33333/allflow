enum SourceType {
  text,
  image,
  voice,
  share,
  manual,
}

class TaskSource {
  TaskSource({
    required this.id,
    required this.userId,
    required this.sourceType,
    this.rawText,
    this.sourceSummary,
    this.saveRawText = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String userId;
  final SourceType sourceType;
  final String? rawText;
  final String? sourceSummary;
  final bool saveRawText;
  final DateTime createdAt;
}
