import 'dart:convert';

import 'package:uuid/uuid.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/daos/task_dao.dart';
import 'package:allflow/data/local/daos/sync_operation_dao.dart';
import 'package:allflow/data/sync/sync_log.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/core/mappers/task_mapper.dart';
import 'package:drift/drift.dart';

class TaskRepository {
  TaskRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();

  TaskDao get _taskDao => _db.taskDao;
  SyncOperationDao get _syncDao => _db.syncOperationDao;

  Future<List<Task>> getAll() async {
    final rows = await _taskDao.getAll();
    return rows.map(localTaskToModel).toList();
  }

  Stream<List<Task>> watchAll() {
    return _taskDao.watchAll().map(
          (rows) => rows.map(localTaskToModel).toList(),
        );
  }

  Future<Task?> getById(String id) async {
    final row = await _taskDao.getById(id);
    return row == null ? null : localTaskToModel(row);
  }

  Future<List<Task>> getByDate(DateTime date) async {
    final rows = await _taskDao.getByDate(date);
    return rows.map(localTaskToModel).toList();
  }

  Future<List<Task>> getOverdue() async {
    final rows = await _taskDao.getOverdue();
    return rows.map(localTaskToModel).toList();
  }

  Future<Task> create(Task task) async {
    final now = DateTime.now();
    final t = Task(
      id: task.id.isEmpty ? _uuid.v4() : task.id,
      userId: task.userId,
      title: task.title,
      dueAt: task.dueAt,
      courseId: task.courseId,
      courseName: task.courseName,
      isImportant: task.isImportant,
      status: task.status,
      note: task.note,
      sourceId: task.sourceId,
      sourceText: task.sourceText,
      createdAt: now,
      updatedAt: now,
    );
    await _taskDao.insert(taskToCompanion(t));
    await _syncDao.enqueue(SyncOperationsCompanion(
      id: Value(_uuid.v4()),
      entityType: const Value('task'),
      entityId: Value(t.id),
      operation: const Value('create'),
      payloadJson: Value(jsonEncode(taskToJson(t))),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));
    SyncLog.info('enqueue task create: task_id=${t.id} user_id=${t.userId}');
    return t;
  }

  Future<void> update(Task task) async {
    final now = DateTime.now();
    final t = Task(
      id: task.id,
      userId: task.userId,
      title: task.title,
      dueAt: task.dueAt,
      courseId: task.courseId,
      courseName: task.courseName,
      isImportant: task.isImportant,
      isCompleted: task.isCompleted,
      status: task.status,
      completedAt: task.completedAt,
      note: task.note,
      sourceId: task.sourceId,
      sourceText: task.sourceText,
      sharedTaskId: task.sharedTaskId,
      spaceId: task.spaceId,
      createdAt: task.createdAt,
      updatedAt: now,
    );
    await _taskDao.updateRow(taskToCompanion(t));
    await _enqueueOrMerge(
      entityId: t.id,
      operation: 'update',
      payloadJson: jsonEncode(taskToJson(t)),
      now: now,
    );
    SyncLog.info('enqueue task update: task_id=${t.id} user_id=${t.userId}');
  }

  /// 入队前查同实体同操作的未完成 op，存在则覆盖 payload 而非追加。
  /// 避免快速连续编辑产生 N 条等价 update。
  Future<void> _enqueueOrMerge({
    required String entityId,
    required String operation,
    required String payloadJson,
    required DateTime now,
  }) async {
    final existing = await _syncDao.findLatestPendingForEntity(
      entityType: 'task',
      entityId: entityId,
      operation: operation,
    );
    if (existing != null) {
      await _syncDao.updatePayload(
        id: existing.id,
        payloadJson: payloadJson,
        updatedAt: now,
      );
      return;
    }
    await _syncDao.enqueue(SyncOperationsCompanion(
      id: Value(_uuid.v4()),
      entityType: const Value('task'),
      entityId: Value(entityId),
      operation: Value(operation),
      payloadJson: Value(payloadJson),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));
  }

  Future<void> complete(String id) async {
    final task = await getById(id);
    if (task == null) return;
    final now = DateTime.now();
    final updated = Task(
      id: task.id,
      userId: task.userId,
      title: task.title,
      dueAt: task.dueAt,
      courseId: task.courseId,
      courseName: task.courseName,
      isImportant: task.isImportant,
      isCompleted: true,
      status: TaskStatus.completed,
      completedAt: now,
      note: task.note,
      sourceId: task.sourceId,
      sourceText: task.sourceText,
      sharedTaskId: task.sharedTaskId,
      spaceId: task.spaceId,
      createdAt: task.createdAt,
      updatedAt: now,
    );
    await update(updated);
  }

  Future<void> softDelete(String id) async {
    await _taskDao.softDelete(id);
    final now = DateTime.now();
    await _syncDao.enqueue(SyncOperationsCompanion(
      id: Value(_uuid.v4()),
      entityType: const Value('task'),
      entityId: Value(id),
      operation: const Value('delete'),
      payloadJson: Value(jsonEncode(<String, dynamic>{'id': id})),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));
    SyncLog.info('enqueue task delete: task_id=$id');
  }
}
