import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/sync_operations.dart';

part 'sync_operation_dao.g.dart';

@DriftAccessor(tables: [SyncOperations])
class SyncOperationDao extends DatabaseAccessor<AppDatabase>
    with _$SyncOperationDaoMixin {
  SyncOperationDao(super.db);

  Future<List<SyncOperation>> getOutstanding() => (select(syncOperations)
        ..where(
          (t) => t.status.equals('pending') | t.status.equals('failed'),
        )
        ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
      .get();

  Future<List<SyncOperation>> getRecent({int limit = 50}) =>
      (select(syncOperations)
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
            ..limit(limit))
          .get();

  Future<List<SyncOperation>> getByEntityTypes(Iterable<String> entityTypes) {
    final values = entityTypes.toList(growable: false);
    if (values.isEmpty) return Future.value(const []);
    return (select(syncOperations)
          ..where((t) => t.entityType.isIn(values))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  /// Fetch ops ready to push.
  /// - status == 'pending' 直接返回
  /// - status == 'failed' 仅当退避窗口已过期时返回（避免每次 push 都重试）
  Future<List<SyncOperation>> getPending() async {
    final rows = await (select(syncOperations)
          ..where(
            (t) => t.status.equals('pending') | t.status.equals('failed'),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    final now = DateTime.now();
    return rows.where((op) {
      if (op.status == 'pending') return true;
      final nextRetryAt = op.updatedAt.add(_backoffDuration(op.retryCount));
      return !now.isBefore(nextRetryAt);
    }).toList();
  }

  /// 指数退避：30s → 1m → 2m → 4m → 8m，封顶 10m。
  static Duration _backoffDuration(int retryCount) {
    const baseSeconds = 30;
    final exp = retryCount.clamp(0, 5);
    final seconds = baseSeconds * (1 << exp);
    return Duration(seconds: seconds.clamp(0, 600));
  }

  /// 查找同实体同操作的最近一条未完成 op，用于入队前合并。
  Future<SyncOperation?> findLatestPendingForEntity({
    required String entityType,
    required String entityId,
    required String operation,
  }) {
    return (select(syncOperations)
          ..where((t) =>
              t.entityType.equals(entityType) &
              t.entityId.equals(entityId) &
              t.operation.equals(operation) &
              (t.status.equals('pending') | t.status.equals('failed')))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<List<SyncOperation>> getPendingForEntity({
    required String entityType,
    required String entityId,
  }) {
    return (select(syncOperations)
          ..where((t) =>
              t.entityType.equals(entityType) &
              t.entityId.equals(entityId) &
              (t.status.equals('pending') | t.status.equals('failed')))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  /// 合并写入：覆盖 payload，重置 retry 状态。
  Future<int> updatePayload({
    required String id,
    required String payloadJson,
    required DateTime updatedAt,
  }) {
    return (update(syncOperations)..where((t) => t.id.equals(id)))
        .write(SyncOperationsCompanion(
      payloadJson: Value(payloadJson),
      status: const Value('pending'),
      retryCount: const Value(0),
      lastError: const Value(null),
      updatedAt: Value(updatedAt),
    ));
  }

  Future<int> enqueue(SyncOperationsCompanion entry) =>
      into(syncOperations).insert(entry);

  Future<void> enqueueAll(List<SyncOperationsCompanion> entries) {
    if (entries.isEmpty) return Future.value();
    return batch((batch) {
      batch.insertAll(syncOperations, entries);
    });
  }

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
