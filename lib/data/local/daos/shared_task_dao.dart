import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/local_shared_tasks.dart';
import 'package:allflow/data/local/tables/local_shared_task_receipts.dart';

part 'shared_task_dao.g.dart';

@DriftAccessor(tables: [LocalSharedTasks, LocalSharedTaskReceipts])
class SharedTaskDao extends DatabaseAccessor<AppDatabase>
    with _$SharedTaskDaoMixin {
  SharedTaskDao(super.db);

  Future<List<LocalSharedTask>> getAll() =>
      (select(localSharedTasks)..where((t) => t.deletedAt.isNull())).get();

  Stream<List<LocalSharedTask>> watchAll() =>
      (select(localSharedTasks)..where((t) => t.deletedAt.isNull())).watch();

  Future<List<LocalSharedTask>> getBySpaceId(String spaceId) =>
      (select(localSharedTasks)
            ..where((t) => t.spaceId.equals(spaceId))
            ..where((t) => t.deletedAt.isNull()))
          .get();

  Future<int> insert(LocalSharedTasksCompanion entry) =>
      into(localSharedTasks).insert(entry);

  Future<List<LocalSharedTaskReceipt>> getPendingReceipts(String userId) =>
      (select(localSharedTaskReceipts)
            ..where((r) => r.userId.equals(userId))
            ..where((r) => r.status.equals('pending')))
          .get();

  Future<List<LocalSharedTaskReceipt>> getReceiptsByUser(String userId) =>
      (select(localSharedTaskReceipts)..where((r) => r.userId.equals(userId)))
          .get();

  Future<int> insertReceipt(LocalSharedTaskReceiptsCompanion entry) =>
      into(localSharedTaskReceipts).insert(entry);
}
