import 'package:allflow/models/space.dart';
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
    inviteCode: Value(s.inviteCode),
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
    'invite_code': s.inviteCode,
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
    'joined_at': member.joinedAt.toUtc().toIso8601String(),
  };
}

LocalSpaceMembersCompanion spaceMemberFromRemote(Map<String, dynamic> r) {
  return LocalSpaceMembersCompanion.insert(
    id: r['id'] as String,
    spaceId: r['space_id'] as String,
    userId: r['user_id'] as String,
    role: r['role'] as String? ?? 'member',
    joinedAt: _parseDate(r['joined_at']) ?? DateTime.now(),
  );
}

DateTime? _parseDate(Object? value) {
  if (value == null) return null;
  return DateTime.parse(value as String);
}
