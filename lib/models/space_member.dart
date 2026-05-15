enum SpaceMemberRole {
  owner,
  admin,
  member,
}

class SpaceMember {
  SpaceMember({
    required this.id,
    required this.spaceId,
    required this.userId,
    required this.role,
    DateTime? joinedAt,
  }) : joinedAt = joinedAt ?? DateTime.now();

  final String id;
  final String spaceId;
  final String userId;
  final SpaceMemberRole role;
  final DateTime joinedAt;
}
