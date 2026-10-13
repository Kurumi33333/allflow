import 'dart:convert';

import 'package:uuid/uuid.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/sync/sync_operation_writer.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/core/mappers/space_mapper.dart';
import 'package:drift/drift.dart';

part '_space_repository_members.dart';

class SpaceMemberPermissionException implements Exception {
  const SpaceMemberPermissionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SpaceRepository {
  SpaceRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();
  static const _spaceEntityType = 'space';
  static const _spaceMemberEntityType = 'space_member';
  static const _spaceMemberPreferenceEntityType = 'space_member_preference';
  static const _spaceOwnerTransferEntityType = 'space_owner_transfer';

  Future<List<Space>> getAll({String? userId}) async {
    final rows = await _db.spaceDao.getAll();
    return _withLocalMemberCounts(rows, userId);
  }

  Stream<List<Space>> watchAll({String? userId}) {
    return _db.spaceDao.watchAll().asyncMap(
          (rows) => _withLocalMemberCounts(rows, userId),
        );
  }

  Stream<List<SpaceMember>> watchActiveMembers() {
    return _db.spaceDao.watchActiveMembers().map(
          (rows) => rows.map(localSpaceMemberToModel).toList(growable: false),
        );
  }

  Stream<List<Space>> watchPendingApplications(String userId) {
    return _db.spaceDao.watchAll().asyncMap((rows) async {
      final members = await _db.spaceDao.getAllMembers();
      final pendingSpaceIds = {
        for (final member in members)
          if (member.userId == userId && member.status == 'pending')
            member.spaceId,
      };
      return rows
          .where((row) => pendingSpaceIds.contains(row.id))
          .map((row) => _spaceWithMemberCount(row, null))
          .toList();
    });
  }

  Stream<List<String>> watchPinnedSpaceIds(String userId) {
    return _db.spaceDao.watchActiveMembersByUserId(userId).map((members) {
      final pinned = [
        for (final member in members)
          if (member.pinnedAt != null) member,
      ]..sort((a, b) => b.pinnedAt!.compareTo(a.pinnedAt!));
      return [for (final member in pinned) member.spaceId];
    });
  }

  Future<Space?> getById(String id) async {
    final row = await _db.spaceDao.getById(id);
    if (row == null) return null;
    return _withLocalMemberCount(row);
  }

  Future<Space> create(
    Space space, {
    String? ownerDisplayName,
    String? ownerAvatarUrl,
  }) async {
    final now = DateTime.now();
    final id = space.id.isEmpty ? _uuid.v4() : space.id;
    final s = Space(
      id: id,
      name: space.name,
      type: space.type,
      ownerId: space.ownerId,
      inviteCode: space.inviteCode ?? spaceInviteCodeFromId(id),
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
          status: const Value('active'),
          displayName: Value(_nonEmpty(ownerDisplayName)),
          avatarUrl: Value(_nonEmpty(ownerAvatarUrl)),
          joinedAt: now,
          updatedAt: Value(now),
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

  String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  Future<Space> saveJoinedSpace(Space space) async {
    await _db.spaceDao.insert(spaceToCompanion(space));
    final row = await _db.spaceDao.getById(space.id);
    if (row == null) return space;
    return _withLocalMemberCount(row);
  }

  Future<Space> rename(String id, String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Space name cannot be empty');
    }
    final current = await _db.spaceDao.getById(id);
    if (current == null) {
      throw StateError('Space not found: $id');
    }
    final now = DateTime.now();
    final updated = Space(
      id: current.id,
      name: trimmedName,
      type: current.type,
      ownerId: current.ownerId,
      inviteCode: current.inviteCode,
      memberCount: current.memberCount,
      deletedAt: current.deletedAt,
      createdAt: current.createdAt,
      updatedAt: now,
    );
    await _db.spaceDao.updateRow(spaceToCompanion(updated));
    await _syncWriter.enqueueOrMerge(
      entityType: _spaceEntityType,
      entityId: updated.id,
      operation: 'update',
      payloadJson: jsonEncode(spaceToJson(updated)),
      now: now,
    );
    return _withLocalMemberCount((await _db.spaceDao.getById(id))!);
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

  // --- Private helpers (shared with extension) ---

  SyncOperationWriter get _syncWriter =>
      SyncOperationWriter(_db.syncOperationDao);

  Future<List<Space>> _withLocalMemberCounts(
    List<LocalSpace> rows,
    String? userId,
  ) async {
    final members = await _db.spaceDao.getActiveMembers();
    final counts = <String, int>{};
    final activeSpaceIdsForUser = <String>{};
    for (final member in members) {
      counts[member.spaceId] = (counts[member.spaceId] ?? 0) + 1;
      if (member.userId == userId) {
        activeSpaceIdsForUser.add(member.spaceId);
      }
    }
    final visibleRows = userId == null
        ? rows
        : rows.where(
            (row) =>
                row.ownerId == userId || activeSpaceIdsForUser.contains(row.id),
          );
    return visibleRows
        .map((row) => _spaceWithMemberCount(row, counts[row.id]))
        .toList();
  }

  Future<Space> _withLocalMemberCount(LocalSpace row) async {
    final members = await _db.spaceDao.getActiveMembersBySpaceId(row.id);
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

  Future<_SpaceMemberPermissions> _permissions({
    required String spaceId,
    required String userId,
  }) async {
    final space = await _requiredSpace(spaceId);
    final row = await _db.spaceDao.getMemberBySpaceAndUser(
      spaceId: spaceId,
      userId: userId,
    );
    final member = row == null ? null : localSpaceMemberToModel(row);
    final active = member?.status == SpaceMemberStatus.active;
    final isOwner = space.ownerId == userId ||
        (active && member?.role == SpaceMemberRole.owner);
    final isAdmin =
        isOwner || (active && member?.role == SpaceMemberRole.admin);
    return _SpaceMemberPermissions(
      isOwner: isOwner,
      isAdmin: isAdmin,
      isActive: active || isOwner,
      role: isOwner ? SpaceMemberRole.owner : member?.role,
      status: isOwner ? SpaceMemberStatus.active : member?.status,
    );
  }

  Future<void> _ensureCanApprove({
    required String spaceId,
    required String actorUserId,
  }) async {
    final actor = await _permissions(spaceId: spaceId, userId: actorUserId);
    if (!actor.isAdmin) {
      throw const SpaceMemberPermissionException('没有权限审核成员');
    }
  }

  Future<LocalSpace> _requiredSpace(String id) async {
    final space = await _db.spaceDao.getById(id);
    if (space == null || space.deletedAt != null) {
      throw StateError('Space not found: $id');
    }
    return space;
  }

  Future<SpaceMember> _requiredMember({
    required String spaceId,
    required String userId,
  }) async {
    final row = await _db.spaceDao.getMemberBySpaceAndUser(
      spaceId: spaceId,
      userId: userId,
    );
    if (row == null) {
      throw StateError('Space member not found: $spaceId/$userId');
    }
    return localSpaceMemberToModel(row);
  }
}

class _SpaceMemberPermissions {
  const _SpaceMemberPermissions({
    required this.isOwner,
    required this.isAdmin,
    required this.isActive,
    required this.role,
    required this.status,
  });

  final bool isOwner;
  final bool isAdmin;
  final bool isActive;
  final SpaceMemberRole? role;
  final SpaceMemberStatus? status;
}
