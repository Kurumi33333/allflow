import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:drift/drift.dart';

Space localSpaceToModel(LocalSpace row) {
  return Space(
    id: row.id,
    name: row.name,
    type: row.type,
    ownerId: row.ownerId,
    inviteCode: row.inviteCode,
    memberCount: row.memberCount,
    deletedAt: row.deletedAt,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

LocalSpacesCompanion spaceToCompanion(Space s) {
  return LocalSpacesCompanion(
    id: Value(s.id),
    name: Value(s.name),
    type: Value(s.type),
    ownerId: Value(s.ownerId),
    inviteCode: Value(s.resolvedInviteCode),
    memberCount: Value(s.memberCount),
    deletedAt: Value(s.deletedAt),
    createdAt: Value(s.createdAt),
    updatedAt: Value(s.updatedAt),
  );
}

Map<String, dynamic> spaceToJson(Space s) {
  return {
    'id': s.id,
    'name': s.name,
    'type': s.type,
    'owner_id': s.ownerId,
    'invite_code': s.resolvedInviteCode,
    'deleted_at': s.deletedAt?.toUtc().toIso8601String(),
    'created_at': s.createdAt.toUtc().toIso8601String(),
    'updated_at': s.updatedAt.toUtc().toIso8601String(),
  };
}

LocalSpacesCompanion spaceFromRemote(Map<String, dynamic> r) {
  return LocalSpacesCompanion(
    id: Value(r['id'] as String),
    name: Value(r['name'] as String),
    type: Value(r['type'] as String? ?? 'class'),
    ownerId: Value(r['owner_id'] as String?),
    inviteCode: Value(r['invite_code'] as String?),
    memberCount: Value((r['space_members'] as List?)?.length ?? 0),
    deletedAt: Value(_parseDate(r['deleted_at'])),
    createdAt: Value(_parseDate(r['created_at']) ?? DateTime.now()),
    updatedAt: Value(_parseDate(r['updated_at']) ?? DateTime.now()),
  );
}

Map<String, dynamic> spaceMemberToJson(LocalSpaceMember member) {
  return {
    'id': member.id,
    'space_id': member.spaceId,
    'user_id': member.userId,
    'role': member.role,
    'status': member.status,
    'display_name': member.displayName,
    'avatar_url': member.avatarUrl,
    'joined_at': member.joinedAt.toUtc().toIso8601String(),
    'updated_at': member.updatedAt.toUtc().toIso8601String(),
    'pinned_at': member.pinnedAt?.toUtc().toIso8601String(),
    'approved_by': member.approvedBy,
    'approved_at': member.approvedAt?.toUtc().toIso8601String(),
    'removed_by': member.removedBy,
    'removed_at': member.removedAt?.toUtc().toIso8601String(),
  };
}

LocalSpaceMembersCompanion spaceMemberFromRemote(Map<String, dynamic> r) {
  return LocalSpaceMembersCompanion.insert(
    id: r['id'] as String,
    spaceId: r['space_id'] as String,
    userId: r['user_id'] as String,
    role: r['role'] as String? ?? 'member',
    status: Value(r['status'] as String? ?? 'active'),
    displayName: Value(r['display_name'] as String?),
    avatarUrl: Value(r['avatar_url'] as String?),
    joinedAt: _parseDate(r['joined_at']) ?? DateTime.now(),
    updatedAt: Value(
      _parseDate(r['updated_at']) ??
          _parseDate(r['joined_at']) ??
          DateTime.now(),
    ),
    pinnedAt: Value(_parseDate(r['pinned_at'])),
    approvedBy: Value(r['approved_by'] as String?),
    approvedAt: Value(_parseDate(r['approved_at'])),
    removedBy: Value(r['removed_by'] as String?),
    removedAt: Value(_parseDate(r['removed_at'])),
  );
}

SpaceMember localSpaceMemberToModel(LocalSpaceMember row) {
  return SpaceMember(
    id: row.id,
    spaceId: row.spaceId,
    userId: row.userId,
    role: _roleFromString(row.role),
    status: _statusFromString(row.status),
    displayName: row.displayName,
    avatarUrl: row.avatarUrl,
    joinedAt: row.joinedAt,
    updatedAt: row.updatedAt,
    pinnedAt: row.pinnedAt,
    approvedBy: row.approvedBy,
    approvedAt: row.approvedAt,
    removedBy: row.removedBy,
    removedAt: row.removedAt,
  );
}

LocalSpaceMembersCompanion spaceMemberToCompanion(SpaceMember member) {
  return LocalSpaceMembersCompanion.insert(
    id: member.id,
    spaceId: member.spaceId,
    userId: member.userId,
    role: member.role.name,
    status: Value(member.status.name),
    displayName: Value(member.displayName),
    avatarUrl: Value(member.avatarUrl),
    joinedAt: member.joinedAt,
    updatedAt: Value(member.updatedAt),
    pinnedAt: Value(member.pinnedAt),
    approvedBy: Value(member.approvedBy),
    approvedAt: Value(member.approvedAt),
    removedBy: Value(member.removedBy),
    removedAt: Value(member.removedAt),
  );
}

SpaceMemberRole _roleFromString(String value) {
  return SpaceMemberRole.values.firstWhere(
    (role) => role.name == value,
    orElse: () => SpaceMemberRole.member,
  );
}

SpaceMemberStatus _statusFromString(String value) {
  return SpaceMemberStatus.values.firstWhere(
    (status) => status.name == value,
    orElse: () => SpaceMemberStatus.active,
  );
}

DateTime? _parseDate(Object? value) {
  if (value == null) return null;
  return DateTime.parse(value as String);
}
