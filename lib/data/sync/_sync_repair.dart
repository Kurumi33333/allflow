part of 'sync_engine.dart';

extension SyncEngineRepair on SyncEngine {
  Future<void> repairUnsyncedSpaces() async {
    final spacesFuture = _db.spaceDao.getAll();
    final membersFuture = _db.spaceDao.getAllMembers();
    final trackedOpsFuture = _db.syncOperationDao.getByEntityTypes(
      const ['space', 'space_member'],
    );
    final spaces = await spacesFuture;
    final members = await membersFuture;
    final trackedOps = await trackedOpsFuture;
    if (spaces.isEmpty && members.isEmpty) return;
    final trackedKeys = {
      for (final op in trackedOps) '${op.entityType}:${op.entityId}',
    };
    final now = DateTime.now();
    final repairs = <SyncOperationsCompanion>[];
    for (final space in spaces) {
      if (trackedKeys.contains('space:${space.id}')) continue;
      final model = localSpaceToModel(space);
      repairs.add(
        SyncOperationsCompanion.insert(
          id: const Uuid().v4(),
          entityType: 'space',
          entityId: space.id,
          operation: 'create',
          payloadJson: jsonEncode(spaceToJson(model)),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    for (final member in members) {
      if (trackedKeys.contains('space_member:${member.id}')) continue;
      repairs.add(
        SyncOperationsCompanion.insert(
          id: const Uuid().v4(),
          entityType: 'space_member',
          entityId: member.id,
          operation: 'create',
          payloadJson: jsonEncode(spaceMemberToJson(member)),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    await _db.syncOperationDao.enqueueAll(repairs);
    if (repairs.isNotEmpty) {
      SyncLog.info(
        'repair: re-enqueued ${repairs.length} space/member ops',
      );
    }
  }
}
