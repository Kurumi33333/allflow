import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/local_spaces.dart';
import 'package:allflow/data/local/tables/local_space_members.dart';

part 'space_dao.g.dart';

@DriftAccessor(tables: [LocalSpaces, LocalSpaceMembers])
class SpaceDao extends DatabaseAccessor<AppDatabase> with _$SpaceDaoMixin {
  SpaceDao(super.db);

  Future<List<LocalSpace>> getAll() =>
      (select(localSpaces)..where((t) => t.deletedAt.isNull())).get();

  Stream<List<LocalSpace>> watchAll() {
    return customSelect(
      'SELECT local_spaces.* FROM local_spaces '
      'LEFT JOIN local_space_members '
      'ON local_space_members.space_id = local_spaces.id '
      'WHERE local_spaces.deleted_at IS NULL '
      'GROUP BY local_spaces.id',
      readsFrom: {localSpaces, localSpaceMembers},
    ).watch().map(
          (rows) => rows.map((row) => localSpaces.map(row.data)).toList(),
        );
  }

  Future<LocalSpace?> getById(String id) =>
      (select(localSpaces)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insert(LocalSpacesCompanion entry) =>
      into(localSpaces).insertOnConflictUpdate(entry);

  Future<void> upsertAllSpaces(List<LocalSpacesCompanion> entries) {
    if (entries.isEmpty) return Future.value();
    return batch((batch) {
      batch.insertAllOnConflictUpdate(localSpaces, entries);
    });
  }

  Future<bool> updateRow(LocalSpacesCompanion entry) =>
      update(localSpaces).replace(entry);

  Future<int> softDelete(String id) =>
      (update(localSpaces)..where((t) => t.id.equals(id)))
          .write(LocalSpacesCompanion(deletedAt: Value(DateTime.now())));

  Future<int> upsertMember(LocalSpaceMembersCompanion entry) =>
      into(localSpaceMembers).insertOnConflictUpdate(entry);

  Future<void> upsertAllMembers(List<LocalSpaceMembersCompanion> entries) {
    if (entries.isEmpty) return Future.value();
    return batch((batch) {
      batch.insertAllOnConflictUpdate(localSpaceMembers, entries);
    });
  }

  Future<List<LocalSpaceMember>> getMembersBySpaceId(String spaceId) =>
      (select(localSpaceMembers)..where((m) => m.spaceId.equals(spaceId)))
          .get();

  Stream<List<LocalSpaceMember>> watchMembersBySpaceId(String spaceId) {
    return (select(localSpaceMembers)
          ..where((m) => m.spaceId.equals(spaceId))
          ..orderBy([(m) => OrderingTerm.asc(m.joinedAt)]))
        .watch();
  }

  Future<List<LocalSpaceMember>> getActiveMembersBySpaceId(String spaceId) =>
      (select(localSpaceMembers)
            ..where(
              (m) => m.spaceId.equals(spaceId) & m.status.equals('active'),
            ))
          .get();

  Stream<List<LocalSpaceMember>> watchActiveMembersByUserId(String userId) {
    return (select(localSpaceMembers)
          ..where(
            (m) => m.userId.equals(userId) & m.status.equals('active'),
          )
          ..orderBy([(m) => OrderingTerm.desc(m.updatedAt)]))
        .watch();
  }

  Stream<List<LocalSpaceMember>> watchActiveMembersBySpaceId(String spaceId) {
    return (select(localSpaceMembers)
          ..where(
            (m) => m.spaceId.equals(spaceId) & m.status.equals('active'),
          )
          ..orderBy([(m) => OrderingTerm.asc(m.joinedAt)]))
        .watch();
  }

  Stream<List<LocalSpaceMember>> watchPendingMembersBySpaceId(String spaceId) {
    return (select(localSpaceMembers)
          ..where(
            (m) => m.spaceId.equals(spaceId) & m.status.equals('pending'),
          )
          ..orderBy([(m) => OrderingTerm.asc(m.joinedAt)]))
        .watch();
  }

  Future<LocalSpaceMember?> getMemberBySpaceAndUser({
    required String spaceId,
    required String userId,
  }) {
    return (select(localSpaceMembers)
          ..where((m) => m.spaceId.equals(spaceId) & m.userId.equals(userId))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<List<LocalSpaceMember>> getAllMembers() =>
      select(localSpaceMembers).get();

  Stream<List<LocalSpaceMember>> watchActiveMembers() {
    return (select(localSpaceMembers)
          ..where((m) => m.status.equals('active'))
          ..orderBy([(m) => OrderingTerm.asc(m.joinedAt)]))
        .watch();
  }

  Future<List<LocalSpaceMember>> getActiveMembers() =>
      (select(localSpaceMembers)..where((m) => m.status.equals('active')))
          .get();
}
