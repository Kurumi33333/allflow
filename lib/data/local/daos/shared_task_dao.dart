import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/local_shared_tasks.dart';
import 'package:allflow/data/local/tables/local_shared_task_receipts.dart';
import 'package:allflow/data/local/tables/local_shared_task_update_events.dart';

part 'shared_task_dao.g.dart';

@DriftAccessor(tables: [
  LocalSharedTasks,
  LocalSharedTaskReceipts,
  LocalSharedTaskUpdateEvents,
])
class SharedTaskDao extends DatabaseAccessor<AppDatabase>
    with _$SharedTaskDaoMixin {
  SharedTaskDao(super.db);

  Future<List<LocalSharedTask>> getAll() =>
      (select(localSharedTasks)..where((t) => t.deletedAt.isNull())).get();

  Stream<List<LocalSharedTask>> watchAll() =>
      (select(localSharedTasks)..where((t) => t.deletedAt.isNull())).watch();

  Stream<List<LocalSharedTask>> watchBySpaceId(String spaceId) {
    return (select(localSharedTasks)
          ..where((t) => t.spaceId.equals(spaceId))
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.dueAt)]))
        .watch();
  }

  Stream<List<LocalSharedTaskReceipt>> watchReceiptsByUser(String userId) =>
      (select(localSharedTaskReceipts)..where((r) => r.userId.equals(userId)))
          .watch();

  Future<List<LocalSharedTask>> getBySpaceId(String spaceId) =>
      (select(localSharedTasks)
            ..where((t) => t.spaceId.equals(spaceId))
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.dueAt)]))
          .get();

  Future<LocalSharedTask?> getById(String id) =>
      (select(localSharedTasks)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<int> insert(LocalSharedTasksCompanion entry) =>
      into(localSharedTasks).insertOnConflictUpdate(entry);

  Future<void> upsertAllTasks(List<LocalSharedTasksCompanion> entries) {
    if (entries.isEmpty) return Future.value();
    return batch((batch) {
      batch.insertAllOnConflictUpdate(localSharedTasks, entries);
    });
  }

  Future<List<LocalSharedTaskReceipt>> getPendingReceipts(String userId) =>
      (select(localSharedTaskReceipts)
            ..where((r) => r.userId.equals(userId))
            ..where((r) => r.status.equals('pending')))
          .get();

  Future<List<LocalSharedTaskReceipt>> getReceiptsByUser(String userId) =>
      (select(localSharedTaskReceipts)..where((r) => r.userId.equals(userId)))
          .get();

  Future<int> insertReceipt(LocalSharedTaskReceiptsCompanion entry) =>
      into(localSharedTaskReceipts).insertOnConflictUpdate(entry);

  Future<void> upsertAllReceipts(
    List<LocalSharedTaskReceiptsCompanion> entries,
  ) {
    if (entries.isEmpty) return Future.value();
    return batch((batch) {
      batch.insertAllOnConflictUpdate(localSharedTaskReceipts, entries);
    });
  }

  Future<LocalSharedTaskReceipt?> getReceiptByTaskAndUser({
    required String sharedTaskId,
    required String userId,
  }) {
    return (select(localSharedTaskReceipts)
          ..where((r) =>
              r.sharedTaskId.equals(sharedTaskId) & r.userId.equals(userId))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> upsertUpdateEvent(LocalSharedTaskUpdateEventsCompanion entry) =>
      into(localSharedTaskUpdateEvents).insertOnConflictUpdate(entry);

  Stream<List<LocalSharedTaskUpdateEvent>> watchUpdateEventsBySpaceId(
    String spaceId, {
    int limit = 30,
  }) {
    return customSelect(
      'SELECT e.* FROM local_shared_task_update_events e '
      'INNER JOIN local_shared_tasks t ON t.id = e.shared_task_id '
      'WHERE t.space_id = ? AND t.deleted_at IS NULL '
      'ORDER BY e.created_at DESC LIMIT ?',
      variables: [
        Variable<String>(spaceId),
        Variable<int>(limit),
      ],
      readsFrom: {
        localSharedTaskUpdateEvents,
        localSharedTasks,
      },
    ).watch().map(
          (rows) => rows
              .map((row) => localSharedTaskUpdateEvents.map(row.data))
              .toList(growable: false),
        );
  }

  Future<void> upsertAllUpdateEvents(
    List<LocalSharedTaskUpdateEventsCompanion> entries,
  ) {
    if (entries.isEmpty) return Future.value();
    return batch((batch) {
      batch.insertAllOnConflictUpdate(localSharedTaskUpdateEvents, entries);
    });
  }
}
