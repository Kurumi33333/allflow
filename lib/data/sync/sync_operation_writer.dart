import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/daos/sync_operation_dao.dart';
import 'package:uuid/uuid.dart';

class SyncOperationWriter {
  SyncOperationWriter(this._dao);

  final SyncOperationDao _dao;
  static const _uuid = Uuid();

  Future<void> enqueueOrMerge({
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
    required DateTime now,
  }) async {
    final pending = await _dao.getPendingForEntity(
      entityType: entityType,
      entityId: entityId,
    );
    final createOp = _findOp(pending, 'create');
    final updateOp = _findOp(pending, 'update');
    final deleteOp = _findOp(pending, 'delete');

    switch (operation) {
      case 'create':
      case 'upsert':
        if (deleteOp != null) return;
        final target = createOp ?? updateOp;
        if (target != null) {
          await _dao.updatePayload(
            id: target.id,
            payloadJson: payloadJson,
            updatedAt: now,
          );
          return;
        }
        await _enqueue(
          entityType: entityType,
          entityId: entityId,
          operation: operation == 'upsert' ? 'update' : operation,
          payloadJson: payloadJson,
          now: now,
        );
        return;
      case 'update':
        if (deleteOp != null) return;
        final target = createOp ?? updateOp;
        if (target != null) {
          await _dao.updatePayload(
            id: target.id,
            payloadJson: payloadJson,
            updatedAt: now,
          );
          return;
        }
        await _enqueue(
          entityType: entityType,
          entityId: entityId,
          operation: operation,
          payloadJson: payloadJson,
          now: now,
        );
        return;
      case 'delete':
        if (createOp != null) {
          await _dao.deleteById(createOp.id);
          if (updateOp != null) {
            await _dao.deleteById(updateOp.id);
          }
          return;
        }
        if (deleteOp != null) return;
        if (updateOp != null) {
          await _dao.deleteById(updateOp.id);
        }
        await _enqueue(
          entityType: entityType,
          entityId: entityId,
          operation: operation,
          payloadJson: payloadJson,
          now: now,
        );
        return;
    }
  }

  Future<void> _enqueue({
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
    required DateTime now,
  }) {
    return _dao.enqueue(
      SyncOperationsCompanion.insert(
        id: _uuid.v4(),
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payloadJson: payloadJson,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  SyncOperation? _findOp(List<SyncOperation> ops, String operation) {
    for (final op in ops) {
      if (op.operation == operation) return op;
    }
    return null;
  }
}
