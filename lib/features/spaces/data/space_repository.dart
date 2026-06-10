import 'dart:convert';

import 'package:uuid/uuid.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/sync/sync_operation_writer.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/core/mappers/space_mapper.dart';
import 'package:drift/drift.dart';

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
  static const _spaceOwnerTransferEntityType = 'space_owner_transfer';
  static const _inviteCodeLength = 8;

  Future<List<Space>> getAll({String? userId}) async {
    final rows = await _db.spaceDao.getAll();
    return _withLocalMemberCounts(rows, userId);
  }

  Stream<List<Space>> watchAll({String? userId}) {
    return _db.spaceDao.watchAll().asyncMap(
          (rows) => _withLocalMemberCounts(rows, userId),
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
          status: const Value('active'),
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

  Future<void> saveJoinedMember({
    required String id,
    required String spaceId,
    required String userId,
    required String role,
    String status = 'active',
    String? displayName,
    String? avatarUrl,
    DateTime? updatedAt,
    String? approvedBy,
    DateTime? approvedAt,
    String? removedBy,
    DateTime? removedAt,
    required DateTime joinedAt,
  }) {
    return _db.spaceDao.upsertMember(
      LocalSpaceMembersCompanion.insert(
        id: id,
        spaceId: spaceId,
        userId: userId,
        role: role,
        status: Value(status),
        displayName: Value(displayName),
        avatarUrl: Value(avatarUrl),
        joinedAt: joinedAt,
        updatedAt: Value(updatedAt ?? joinedAt),
        approvedBy: Value(approvedBy),
        approvedAt: Value(approvedAt),
        removedBy: Value(removedBy),
        removedAt: Value(removedAt),
      ),
    );
  }

  Stream<List<SpaceMember>> watchMembers(String spaceId) {
    return _db.spaceDao
        .watchActiveMembersBySpaceId(spaceId)
        .map((members) => members.map(localSpaceMemberToModel).toList());
  }

  Stream<List<SpaceMember>> watchJoinRequests(String spaceId) {
    return _db.spaceDao
        .watchPendingMembersBySpaceId(spaceId)
        .map((members) => members.map(localSpaceMemberToModel).toList());
  }

  Future<List<SpaceMember>> getMembers(String spaceId) async {
    final rows = await _db.spaceDao.getActiveMembersBySpaceId(spaceId);
    return rows.map(localSpaceMemberToModel).toList();
  }

  Future<List<SpaceMember>> getJoinRequests(String spaceId) async {
    final rows = await _db.spaceDao.getMembersBySpaceId(spaceId);
    return rows
        .where((member) => member.status == 'pending')
        .map(localSpaceMemberToModel)
        .toList();
  }

  Future<SpaceMember?> getMember({
    required String spaceId,
    required String userId,
  }) async {
    final row = await _db.spaceDao.getMemberBySpaceAndUser(
      spaceId: spaceId,
      userId: userId,
    );
    return row == null ? null : localSpaceMemberToModel(row);
  }

  Future<SpaceMember> requestJoin({
    required String spaceId,
    required String userId,
    String? displayName,
    String? avatarUrl,
  }) async {
    final now = DateTime.now();
    final existing = await _db.spaceDao.getMemberBySpaceAndUser(
      spaceId: spaceId,
      userId: userId,
    );
    final member = SpaceMember(
      id: existing?.id ?? _uuid.v4(),
      spaceId: spaceId,
      userId: userId,
      role: SpaceMemberRole.member,
      status: existing?.status == 'active'
          ? SpaceMemberStatus.active
          : SpaceMemberStatus.pending,
      displayName: displayName ?? existing?.displayName,
      avatarUrl: avatarUrl ?? existing?.avatarUrl,
      joinedAt: existing?.joinedAt ?? now,
      updatedAt: now,
      approvedBy: existing?.approvedBy,
      approvedAt: existing?.approvedAt,
    );
    await _upsertMemberAndSync(member, operation: 'upsert', now: now);
    return member;
  }

  Future<SpaceMember> approveMember({
    required String spaceId,
    required String userId,
    required String actorUserId,
  }) async {
    await _ensureCanApprove(spaceId: spaceId, actorUserId: actorUserId);
    final current = await _requiredMember(spaceId: spaceId, userId: userId);
    final now = DateTime.now();
    final updated = _copyMember(
      current,
      status: SpaceMemberStatus.active,
      updatedAt: now,
      approvedBy: actorUserId,
      approvedAt: now,
      removedBy: null,
      removedAt: null,
    );
    await _upsertMemberAndSync(updated, operation: 'upsert', now: now);
    return updated;
  }

  Future<SpaceMember> rejectMember({
    required String spaceId,
    required String userId,
    required String actorUserId,
  }) async {
    await _ensureCanApprove(spaceId: spaceId, actorUserId: actorUserId);
    return _markRemoved(
      spaceId: spaceId,
      userId: userId,
      actorUserId: actorUserId,
    );
  }

  Future<SpaceMember> removeMember({
    required String spaceId,
    required String userId,
    required String actorUserId,
  }) async {
    final actor = await _permissions(spaceId: spaceId, userId: actorUserId);
    final target = await _requiredMember(spaceId: spaceId, userId: userId);
    if (target.role == SpaceMemberRole.owner) {
      throw const SpaceMemberPermissionException('不能移除群主');
    }
    if (!actor.isOwner &&
        !(actor.isAdmin && target.role == SpaceMemberRole.member)) {
      throw const SpaceMemberPermissionException('没有权限移除该成员');
    }
    return _markRemoved(
      spaceId: spaceId,
      userId: userId,
      actorUserId: actorUserId,
    );
  }

  Future<SpaceMember> setRole({
    required String spaceId,
    required String userId,
    required SpaceMemberRole role,
    required String actorUserId,
  }) async {
    final actor = await _permissions(spaceId: spaceId, userId: actorUserId);
    if (!actor.isOwner) {
      throw const SpaceMemberPermissionException('只有群主可以调整权限');
    }
    if (role == SpaceMemberRole.owner) {
      throw const SpaceMemberPermissionException('请使用移交群主');
    }
    final current = await _requiredMember(spaceId: spaceId, userId: userId);
    if (current.role == SpaceMemberRole.owner) {
      throw const SpaceMemberPermissionException('不能直接修改群主权限');
    }
    if (current.status != SpaceMemberStatus.active) {
      throw const SpaceMemberPermissionException('只能调整已加入成员');
    }
    final now = DateTime.now();
    final updated = _copyMember(current, role: role, updatedAt: now);
    await _upsertMemberAndSync(updated, operation: 'upsert', now: now);
    return updated;
  }

  Future<Space> transferOwnership({
    required String spaceId,
    required String newOwnerUserId,
    required String actorUserId,
  }) async {
    final actor = await _permissions(spaceId: spaceId, userId: actorUserId);
    if (!actor.isOwner) {
      throw const SpaceMemberPermissionException('只有群主可以移交权限');
    }
    final space = await _requiredSpace(spaceId);
    final newOwner = await _requiredMember(
      spaceId: spaceId,
      userId: newOwnerUserId,
    );
    if (newOwner.status != SpaceMemberStatus.active) {
      throw const SpaceMemberPermissionException('只能移交给已加入成员');
    }
    final oldOwner = await _requiredMember(
      spaceId: spaceId,
      userId: actorUserId,
    );
    final now = DateTime.now();
    final updatedSpace = Space(
      id: space.id,
      name: space.name,
      type: space.type,
      ownerId: newOwnerUserId,
      inviteCode: space.inviteCode,
      memberCount: space.memberCount,
      deletedAt: space.deletedAt,
      createdAt: space.createdAt,
      updatedAt: now,
    );
    final updatedOldOwner = _copyMember(
      oldOwner,
      role: SpaceMemberRole.admin,
      updatedAt: now,
    );
    final updatedNewOwner = _copyMember(
      newOwner,
      role: SpaceMemberRole.owner,
      status: SpaceMemberStatus.active,
      updatedAt: now,
      approvedBy: newOwner.approvedBy ?? actorUserId,
      approvedAt: newOwner.approvedAt ?? now,
    );
    await _db.transaction(() async {
      await _db.spaceDao.updateRow(spaceToCompanion(updatedSpace));
      await _db.spaceDao.upsertMember(spaceMemberToCompanion(updatedOldOwner));
      await _db.spaceDao.upsertMember(spaceMemberToCompanion(updatedNewOwner));
      await _syncWriter.enqueueOrMerge(
        entityType: _spaceOwnerTransferEntityType,
        entityId: updatedSpace.id,
        operation: 'update',
        payloadJson: jsonEncode(<String, dynamic>{
          'space_id': updatedSpace.id,
          'new_owner_user_id': newOwnerUserId,
          'updated_at': now.toIso8601String(),
        }),
        now: now,
      );
      await _enqueueMemberSync(updatedOldOwner, operation: 'upsert', now: now);
      await _enqueueMemberSync(updatedNewOwner, operation: 'upsert', now: now);
    });
    return _withLocalMemberCount((await _db.spaceDao.getById(spaceId))!);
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

  Future<SpaceMember> _markRemoved({
    required String spaceId,
    required String userId,
    required String actorUserId,
  }) async {
    final current = await _requiredMember(spaceId: spaceId, userId: userId);
    final now = DateTime.now();
    final updated = _copyMember(
      current,
      status: SpaceMemberStatus.removed,
      updatedAt: now,
      removedBy: actorUserId,
      removedAt: now,
    );
    await _upsertMemberAndSync(updated, operation: 'upsert', now: now);
    return updated;
  }

  SpaceMember _copyMember(
    SpaceMember member, {
    SpaceMemberRole? role,
    SpaceMemberStatus? status,
    String? displayName,
    String? avatarUrl,
    DateTime? updatedAt,
    String? approvedBy,
    DateTime? approvedAt,
    String? removedBy,
    DateTime? removedAt,
  }) {
    return SpaceMember(
      id: member.id,
      spaceId: member.spaceId,
      userId: member.userId,
      role: role ?? member.role,
      status: status ?? member.status,
      displayName: displayName ?? member.displayName,
      avatarUrl: avatarUrl ?? member.avatarUrl,
      joinedAt: member.joinedAt,
      updatedAt: updatedAt ?? member.updatedAt,
      approvedBy: approvedBy ?? member.approvedBy,
      approvedAt: approvedAt ?? member.approvedAt,
      removedBy: status == SpaceMemberStatus.active
          ? removedBy
          : removedBy ?? member.removedBy,
      removedAt: status == SpaceMemberStatus.active
          ? removedAt
          : removedAt ?? member.removedAt,
    );
  }

  Future<void> _upsertMemberAndSync(
    SpaceMember member, {
    required String operation,
    required DateTime now,
  }) async {
    await _db.spaceDao.upsertMember(spaceMemberToCompanion(member));
    await _enqueueMemberSync(member, operation: operation, now: now);
  }

  Future<void> _enqueueMemberSync(
    SpaceMember member, {
    required String operation,
    required DateTime now,
  }) async {
    final saved = await _db.spaceDao.getMemberBySpaceAndUser(
      spaceId: member.spaceId,
      userId: member.userId,
    );
    if (saved == null) return;
    await _syncWriter.enqueueOrMerge(
      entityType: _spaceMemberEntityType,
      entityId: saved.id,
      operation: operation,
      payloadJson: jsonEncode(spaceMemberToJson(saved)),
      now: now,
    );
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
