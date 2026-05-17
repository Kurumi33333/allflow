import 'package:allflow/core/mappers/shared_task_mapper.dart';
import 'package:allflow/core/mappers/task_mapper.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/daos/shared_task_dao.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class SharedTaskRepository {
  SharedTaskRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  SharedTaskDao get _dao => _db.sharedTaskDao;

  Future<List<SharedTask>> getVisible({required String userId}) async {
    final tasks = await _dao.getAll();
    final receipts = await _dao.getReceiptsByUser(userId);
    final hiddenIds = receipts
        .where((receipt) => receipt.status != 'pending')
        .map((receipt) => receipt.sharedTaskId)
        .toSet();
    return tasks
        .where((task) => !hiddenIds.contains(task.id))
        .map(localSharedTaskToModel)
        .toList();
  }

  Future<Task> pullToTodo(SharedTask task, {required String userId}) async {
    final now = DateTime.now();
    final personalTask = Task(
      id: _uuid.v4(),
      userId: userId,
      title: task.title,
      dueAt: task.dueAt,
      courseName: task.spaceName,
      isImportant: task.isImportant,
      status: TaskStatus.pending,
      note: task.note,
      sourceText: task.sourceText,
      sharedTaskId: task.id,
      spaceId: task.spaceId,
      createdAt: now,
      updatedAt: now,
    );

    await _db.taskDao.insert(taskToCompanion(personalTask));
    await _dao.insertReceipt(
      LocalSharedTaskReceiptsCompanion.insert(
        id: _uuid.v4(),
        sharedTaskId: task.id,
        userId: userId,
        status: const Value('pulled'),
        personalTaskId: Value(personalTask.id),
        pulledAt: Value(now),
      ),
    );
    return personalTask;
  }

  Future<void> ignoreTask(SharedTask task, {required String userId}) async {
    final now = DateTime.now();
    await _dao.insertReceipt(
      LocalSharedTaskReceiptsCompanion.insert(
        id: _uuid.v4(),
        sharedTaskId: task.id,
        userId: userId,
        status: const Value('ignored'),
        ignoredAt: Value(now),
      ),
    );
  }

  Future<SharedTask> create(SharedTask task) async {
    final id = task.id.isEmpty ? _uuid.v4() : task.id;
    final entry = sharedTaskToCompanion(
      SharedTask(
        id: id,
        title: task.title,
        spaceId: task.spaceId,
        spaceName: task.spaceName,
        dueAt: task.dueAt,
        isImportant: task.isImportant,
        note: task.note,
        sourceText: task.sourceText,
        sourceVisible: task.sourceVisible,
        createdBy: task.createdBy,
        updatedBy: task.updatedBy,
        pulledCount: task.pulledCount,
        postedBy: task.postedBy,
        deletedAt: task.deletedAt,
        createdAt: task.createdAt,
        updatedAt: task.updatedAt,
      ),
    );
    await _dao.insert(entry);
    return SharedTask(
      id: id,
      title: task.title,
      spaceId: task.spaceId,
      spaceName: task.spaceName,
      dueAt: task.dueAt,
      isImportant: task.isImportant,
      note: task.note,
      sourceText: task.sourceText,
      sourceVisible: task.sourceVisible,
      createdBy: task.createdBy,
      updatedBy: task.updatedBy,
      pulledCount: task.pulledCount,
      postedBy: task.postedBy,
      deletedAt: task.deletedAt,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
    );
  }
}
