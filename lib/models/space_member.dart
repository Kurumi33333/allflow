enum SpaceMemberRole {
  owner,
  admin,
  member,
}

enum SpaceMemberStatus {
  pending,
  active,
  removed,
}

class SpaceMember {
  SpaceMember({
    required this.id,
    required this.spaceId,
    required this.userId,
    required this.role,
    this.status = SpaceMemberStatus.active,
    this.displayName,
    this.avatarUrl,
    this.approvedBy,
    this.approvedAt,
    this.removedBy,
    this.removedAt,
    this.pinnedAt,
    DateTime? joinedAt,
    DateTime? updatedAt,
  })  : joinedAt = joinedAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String spaceId;
  final String userId;
  final SpaceMemberRole role;
  final SpaceMemberStatus status;
  final String? displayName;
  final String? avatarUrl;
  final DateTime joinedAt;
  final DateTime updatedAt;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? removedBy;
  final DateTime? removedAt;
  final DateTime? pinnedAt;
}
