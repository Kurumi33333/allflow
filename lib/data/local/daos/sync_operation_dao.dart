import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/sync_operations.dart';

part 'sync_operation_dao.g.dart';

@DriftAccessor(tables: [SyncOperations])
class SyncOperationDao extends DatabaseAccessor<AppDatabase>
    with _$SyncOperationDaoMixin {
  SyncOperationDao(super.db);

  Future<List<SyncOperation>> getPending() => (select(syncOperations)
        ..where(
          (t) => t.status.equals('pending') | t.status.equals('failed'),
        ))
      .get();

  Future<int> enqueue(SyncOperationsCompanion entry) =>
      into(syncOperations).insert(entry);

  Future<int> markSuccess(String id) =>
      (update(syncOperations)..where((t) => t.id.equals(id)))
          .write(SyncOperationsCompanion(
        status: const Value('success'),
        updatedAt: Value(DateTime.now()),
      ));

  Future<void> markFailed(String id, String error) async {
    final row = await (select(syncOperations)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return;
    await (update(syncOperations)..where((t) => t.id.equals(id)))
        .write(SyncOperationsCompanion(
      status: const Value('failed'),
      lastError: Value(error),
      retryCount: Value(row.retryCount + 1),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<int> deleteById(String id) =>
      (delete(syncOperations)..where((t) => t.id.equals(id))).go();

  Future<int> clearAll() => delete(syncOperations).go();
}
