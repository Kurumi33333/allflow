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
