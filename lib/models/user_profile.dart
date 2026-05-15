class UserProfile {
  UserProfile({
    required this.id,
    this.displayName,
    this.avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String? displayName;
  final String? avatarUrl;
  DateTime createdAt;
  DateTime updatedAt;
}
