class Course {
  Course({
    required this.id,
    required this.userId,
    required this.name,
    required this.colorHex,
    this.activeTaskCount = 0,
    this.deletedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String userId;
  final String name;
  final String colorHex;
  final int activeTaskCount;
  DateTime? deletedAt;
  DateTime createdAt;
  DateTime updatedAt;
}
