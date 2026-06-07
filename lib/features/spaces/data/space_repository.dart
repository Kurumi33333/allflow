import 'dart:convert';

import 'package:uuid/uuid.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/sync/sync_operation_writer.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/core/mappers/space_mapper.dart';

class SpaceRepository {
  SpaceRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();
  static const _spaceEntityType = 'space';
  static const _spaceMemberEntityType = 'space_member';
  static const _inviteCodeLength = 8;

  Future<List<Space>> getAll() async {
    final rows = await _db.spaceDao.getAll();
    return _withLocalMemberCounts(rows);
  }

  Stream<List<Space>> watchAll() {
    return _db.spaceDao.watchAll().asyncMap(_withLocalMemberCounts);
  }

  Future<Space?> getById(String id) async {
    final row = await _db.spaceDao.getById(id);
    if (row == null) return null;
    return _withLocalMemberCount(row);
  }

  Future<Space> create(Space space) async {
    final now = DateTime.now();
    final id = space.id.isEmpty ? _uuid.v4() : space.id;
    final s = Space(
      id: id,
      name: space.name,
      type: space.type,
      ownerId: space.ownerId,
      inviteCode: space.inviteCode ?? _inviteCodeFromId(id),
      memberCount: 1,
      createdAt: now,
      updatedAt: now,
    );
    await _db.transaction(() async {
      await _db.spaceDao.insert(spaceToCompanion(s));
      await _syncWriter.enqueueOrMerge(
        entityType: _spaceEntityType,
        entityId: s.id,
        operation: 'create',
        payloadJson: jsonEncode(spaceToJson(s)),
        now: now,
      );
      if (s.ownerId != null) {
        final member = LocalSpaceMembersCompanion.insert(
          id: _uuid.v4(),
          spaceId: s.id,
          userId: s.ownerId!,
          role: 'owner',
          joinedAt: now,
        );
        await _db.spaceDao.upsertMember(member);
        final savedMembers = await _db.spaceDao.getMembersBySpaceId(s.id);
        final savedMember = savedMembers.firstWhere(
          (member) => member.userId == s.ownerId,
        );
        await _syncWriter.enqueueOrMerge(
          entityType: _spaceMemberEntityType,
          entityId: savedMember.id,
          operation: 'create',
          payloadJson: jsonEncode(spaceMemberToJson(savedMember)),
          now: now,
        );
      }
    });
    return s;
  }

  Future<Space> saveJoinedSpace(Space space) async {
    await _db.spaceDao.insert(spaceToCompanion(space));
    final row = await _db.spaceDao.getById(space.id);
    if (row == null) return space;
    return _withLocalMemberCount(row);
  }

  Future<void> saveJoinedMember({
    required String id,
    required String spaceId,
    required String userId,
    required String role,
    required DateTime joinedAt,
  }) {
    return _db.spaceDao.upsertMember(
      LocalSpaceMembersCompanion.insert(
        id: id,
        spaceId: spaceId,
        userId: userId,
        role: role,
        joinedAt: joinedAt,
      ),
    );
  }

  Future<void> softDelete(String id) async {
    await _db.spaceDao.softDelete(id);
    final now = DateTime.now();
    await _syncWriter.enqueueOrMerge(
      entityType: _spaceEntityType,
      entityId: id,
      operation: 'delete',
      payloadJson: jsonEncode(<String, dynamic>{'id': id}),
      now: now,
    );
  }

  SyncOperationWriter get _syncWriter =>
      SyncOperationWriter(_db.syncOperationDao);

  String _inviteCodeFromId(String id) {
    final normalized = id.replaceAll('-', '');
    final end = normalized.length < _inviteCodeLength
        ? normalized.length
        : _inviteCodeLength;
    return normalized.substring(0, end).toUpperCase();
  }

  Future<List<Space>> _withLocalMemberCounts(List<LocalSpace> rows) async {
    final members = await _db.spaceDao.getAllMembers();
    final counts = <String, int>{};
    for (final member in members) {
      counts[member.spaceId] = (counts[member.spaceId] ?? 0) + 1;
    }
    return rows
        .map((row) => _spaceWithMemberCount(row, counts[row.id]))
        .toList();
  }

  Future<Space> _withLocalMemberCount(LocalSpace row) async {
    final members = await _db.spaceDao.getMembersBySpaceId(row.id);
    return _spaceWithMemberCount(row, members.length);
  }

  Space _spaceWithMemberCount(LocalSpace row, int? memberCount) {
    final ownerMinimum = row.ownerId == null ? 0 : 1;
    final resolvedMemberCount = [
      row.memberCount,
      memberCount ?? 0,
      ownerMinimum,
    ].reduce((value, element) => value > element ? value : element);
    return Space(
      id: row.id,
      name: row.name,
      type: row.type,
      ownerId: row.ownerId,
      inviteCode: row.inviteCode,
      memberCount: resolvedMemberCount,
      deletedAt: row.deletedAt,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
