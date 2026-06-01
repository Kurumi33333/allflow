import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/daos/sync_operation_dao.dart';

class SyncQueue {
  SyncQueue(this._db);
  final AppDatabase _db;

  SyncOperationDao get _dao => _db.syncOperationDao;

  Future<List<SyncOperation>> getPendingOps() => _dao.getPending();

  Future<void> markSuccess(String id) => _dao.markSuccess(id);

  Future<void> markFailed(String id, String error) =>
      _dao.markFailed(id, error);

  Future<void> dropOp(String id) => _dao.deleteById(id);

  Future<void> clearAll() => _dao.clearAll();

  Future<int> get pendingCount async {
    final ops = await _dao.getPending();
    return ops.length;
  }
}
