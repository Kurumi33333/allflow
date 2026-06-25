part of 'space_repository.dart';

extension SpaceRepositoryMembers on SpaceRepository {
  Future<void> saveJoinedMember({
    required String id,
    required String spaceId,
    required String userId,
    required String role,
    String status = 'active',
    String? displayName,
    String? avatarUrl,
    DateTime? updatedAt,
    DateTime? pinnedAt,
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
        pinnedAt: Value(pinnedAt),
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

  Future<SpaceMember> setPinned({
    required String spaceId,
    required String userId,
    required bool pinned,
  }) async {
    final current = await _requiredMember(spaceId: spaceId, userId: userId);
    if (current.status != SpaceMemberStatus.active) {
      throw const SpaceMemberPermissionException('只能置顶已加入空间');
    }
    final now = DateTime.now();
    final updated = _copyMember(
      current,
      updatedAt: now,
      pinnedAt: pinned ? now : null,
      clearPinnedAt: !pinned,
    );
    await _db.spaceDao.upsertMember(spaceMemberToCompanion(updated));
    await _enqueueMemberPreferenceSync(updated, now: now);
    return updated;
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
      id: existing?.id ?? SpaceRepository._uuid.v4(),
      spaceId: spaceId,
      userId: userId,
      role: SpaceMemberRole.member,
      status: existing?.status == 'active'
          ? SpaceMemberStatus.active
          : SpaceMemberStatus.pending,
      displayName: displayName ?? existing?.displayName,
      avatarUrl: avatarUrl ?? existing?.avatarUrl,
      pinnedAt: existing?.pinnedAt,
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
        entityType: SpaceRepository._spaceOwnerTransferEntityType,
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
    DateTime? pinnedAt,
    bool clearPinnedAt = false,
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
      pinnedAt: clearPinnedAt ? null : pinnedAt ?? member.pinnedAt,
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
      entityType: SpaceRepository._spaceMemberEntityType,
      entityId: saved.id,
      operation: operation,
      payloadJson: jsonEncode(spaceMemberToJson(saved)),
      now: now,
    );
  }

  Future<void> _enqueueMemberPreferenceSync(
    SpaceMember member, {
    required DateTime now,
  }) async {
    final saved = await _db.spaceDao.getMemberBySpaceAndUser(
      spaceId: member.spaceId,
      userId: member.userId,
    );
    if (saved == null) return;
    await _syncWriter.enqueueOrMerge(
      entityType: SpaceRepository._spaceMemberPreferenceEntityType,
      entityId: saved.id,
      operation: 'update',
      payloadJson: jsonEncode(<String, dynamic>{
        'space_id': saved.spaceId,
        'user_id': saved.userId,
        'pinned_at': saved.pinnedAt?.toUtc().toIso8601String(),
        'updated_at': saved.updatedAt.toUtc().toIso8601String(),
      }),
      now: now,
    );
  }
}
