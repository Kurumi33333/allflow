class Space {
  Space({
    required this.id,
    required this.name,
    required this.type,
    this.ownerId,
    this.inviteCode,
    this.memberCount = 0,
    this.deletedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String name;
  final String type;
  final String? ownerId;
  final String? inviteCode;
  final int memberCount;
  DateTime? deletedAt;
  DateTime createdAt;
  DateTime updatedAt;
}
