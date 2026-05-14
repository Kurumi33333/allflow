class SharedTask {
  SharedTask({
    required this.id,
    required this.title,
    required this.spaceId,
    required this.spaceName,
    required this.dueAt,
    this.pulledCount = 0,
    this.isImportant = false,
    required this.postedBy,
  });

  final String id;
  final String title;
  final String spaceId;
  final String spaceName;
  final DateTime dueAt;
  int pulledCount;
  bool isImportant;
  final String postedBy;
}
