import 'dart:convert';

import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/daos/task_dao.dart';
import 'package:allflow/data/local/daos/sync_operation_dao.dart';
import 'package:allflow/data/sync/sync_log.dart';
import 'package:allflow/data/sync/sync_operation_writer.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/models/course.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/space_task_stats.dart';
import 'package:allflow/core/mappers/course_mapper.dart';
import 'package:allflow/core/mappers/task_mapper.dart';

class TaskRepository {
  TaskRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();

  TaskDao get _taskDao => _db.taskDao;
  SyncOperationDao get _syncDao => _db.syncOperationDao;
  SyncOperationWriter get _syncWriter => SyncOperationWriter(_syncDao);

  Future<List<Task>> getAll() async {
    final rows = await _taskDao.getAll();
    return rows.map(localTaskToModel).toList();
  }

  Future<List<Task>> getIncomplete() async {
    final rows = await _taskDao.getIncomplete();
    return rows.map(localTaskToModel).toList();
  }

  Future<List<Task>> getByIds(Iterable<String> ids) async {
    final rows = await _taskDao.getByIds(ids);
    return rows
        .where((row) => row.deletedAt == null)
        .map(localTaskToModel)
        .toList();
  }

  Stream<List<Task>> watchAll() {
    return _taskDao.watchAll().map(
          (rows) => rows.map(localTaskToModel).toList(),
        );
  }

  Stream<List<Task>> watchInboxTasks({
    int? completedLimit,
    String searchQuery = '',
  }) {
    return _taskDao
        .watchInboxTasks(
          completedLimit: completedLimit,
          searchQuery: searchQuery,
        )
        .map((rows) => rows.map(localTaskToModel).toList());
  }

  Stream<int> watchCompletedCount() => _taskDao.watchCompletedCount();

  Stream<List<Task>> watchActivityBetween(DateTime from, DateTime to) {
    return _taskDao
        .watchActivityBetween(from, to)
        .map((rows) => rows.map(localTaskToModel).toList());
  }

  Stream<List<Task>> watchCalendarTasks(
    DateTime from,
    DateTime to, {
    String searchQuery = '',
  }) {
    return _taskDao
        .watchCalendarTasks(from, to, searchQuery: searchQuery)
        .map((rows) => rows.map(localTaskToModel).toList());
  }

  Stream<Map<String, SpaceTaskStats>> watchSpaceTaskStats() =>
      _taskDao.watchSpaceTaskStats();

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
    final categorized = await _withResolvedCategory(task, now: now);
    final t = Task(
      id: categorized.id.isEmpty ? _uuid.v4() : categorized.id,
      userId: categorized.userId,
      title: categorized.title,
      dueAt: categorized.dueAt,
      courseId: categorized.courseId,
      courseName: categorized.courseName,
      isImportant: categorized.isImportant,
      status: categorized.status,
      note: categorized.note,
      sourceId: categorized.sourceId,
      sourceText: categorized.sourceText,
      sharedTaskId: categorized.sharedTaskId,
      spaceId: categorized.spaceId,
      recurrenceRule: categorized.recurrenceRule,
      recurrenceSourceTaskId: categorized.recurrenceSourceTaskId,
      checklistItems: categorized.checklistItems,
      createdAt: now,
      updatedAt: now,
    );
    await _taskDao.insert(taskToCompanion(t));
    await _syncWriter.enqueueOrMerge(
      entityType: _taskEntityType,
      entityId: t.id,
      operation: _createOperation,
      payloadJson: jsonEncode(taskToJson(t)),
      now: now,
    );
    SyncLog.info('enqueue task create: task_id=${t.id} user_id=${t.userId}');
    return t;
  }

  Future<Task> update(Task task) async {
    final categorized = await _withResolvedCategory(
      task,
      now: DateTime.now(),
    );
    final existing = await _taskDao.getById(categorized.id);
    final now = _updatedAtAfter(DateTime.now(), existing?.updatedAt);
    final t = Task(
      id: categorized.id,
      userId: categorized.userId,
      title: categorized.title,
      dueAt: categorized.dueAt,
      courseId: categorized.courseId,
      courseName: categorized.courseName,
      isImportant: categorized.isImportant,
      isCompleted: categorized.isCompleted,
      status: categorized.status,
      completedAt: categorized.completedAt,
      note: categorized.note,
      sourceId: categorized.sourceId,
      sourceText: categorized.sourceText,
      sharedTaskId: categorized.sharedTaskId,
      spaceId: categorized.spaceId,
      recurrenceRule: categorized.recurrenceRule,
      recurrenceSourceTaskId: categorized.recurrenceSourceTaskId,
      checklistItems: categorized.checklistItems,
      createdAt: categorized.createdAt,
      updatedAt: now,
    );
    await _taskDao.updateRow(taskToCompanion(t));
    await _syncWriter.enqueueOrMerge(
      entityType: _taskEntityType,
      entityId: t.id,
      operation: 'update',
      payloadJson: jsonEncode(taskToJson(t)),
      now: now,
    );
    SyncLog.info('enqueue task update: task_id=${t.id} user_id=${t.userId}');
    return t;
  }

  Future<Task?> completePending(
    Task expected, {
    required DateTime completedAt,
  }) async {
    final updatedAt = _updatedAtAfter(completedAt, expected.updatedAt);
    return _persistTaskUpdate(
      id: expected.id,
      now: updatedAt,
      write: () => _taskDao.updatePendingIfUnchanged(
        id: expected.id,
        expectedUpdatedAt: expected.updatedAt,
        changes: LocalTasksCompanion(
          isCompleted: const Value(true),
          status: Value(TaskStatus.completed.name),
          completedAt: Value(completedAt),
          updatedAt: Value(updatedAt),
        ),
      ),
    );
  }

  Future<Task?> restoreCompletion({
    required Task completedTask,
    required Task originalTask,
  }) async {
    final now = _updatedAtAfter(DateTime.now(), completedTask.updatedAt);
    return _persistTaskUpdate(
      id: completedTask.id,
      now: now,
      write: () => _taskDao.restoreCompletionIfUnchanged(
        id: completedTask.id,
        expectedUpdatedAt: completedTask.updatedAt,
        restoredStatus: originalTask.status,
        completedAt: originalTask.completedAt,
        updatedAt: now,
      ),
    );
  }

  Future<Task?> reschedulePending(
    Task expected,
    DateTime dueAt, {
    DateTime? updatedAt,
  }) async {
    final now = _updatedAtAfter(
      updatedAt ?? DateTime.now(),
      expected.updatedAt,
    );
    return _persistTaskUpdate(
      id: expected.id,
      now: now,
      write: () => _taskDao.updatePendingIfUnchanged(
        id: expected.id,
        expectedUpdatedAt: expected.updatedAt,
        changes: LocalTasksCompanion(
          dueAt: Value(dueAt),
          updatedAt: Value(now),
        ),
      ),
    );
  }

  Future<PendingTaskDeletion?> softDeletePending(Task expected) async {
    return _softDeletePendingTask(
      id: expected.id,
      expectedUpdatedAt: expected.updatedAt,
    );
  }

  Future<bool> softDeleteCreatedRecurringChild({
    required Task child,
    required String sourceTaskId,
  }) async {
    return await _softDeletePendingTask(
          id: child.id,
          expectedUpdatedAt: child.updatedAt,
          recurrenceSourceTaskId: sourceTaskId,
        ) !=
        null;
  }

  Future<Task?> _persistTaskUpdate({
    required String id,
    required DateTime now,
    required Future<int> Function() write,
  }) async {
    return _db.transaction(() async {
      if (await write() != 1) return null;
      final row = await _taskDao.getById(id);
      if (row == null) return null;
      final updated = localTaskToModel(row);
      await _syncWriter.enqueueOrMerge(
        entityType: _taskEntityType,
        entityId: id,
        operation: 'update',
        payloadJson: jsonEncode(taskToJson(updated)),
        now: now,
      );
      SyncLog.info(
          'enqueue task update: task_id=${updated.id} user_id=${updated.userId}');
      return updated;
    });
  }

  Future<PendingTaskDeletion?> _softDeletePendingTask({
    required String id,
    required DateTime expectedUpdatedAt,
    String? recurrenceSourceTaskId,
  }) async {
    final now = _updatedAtAfter(DateTime.now(), expectedUpdatedAt);
    return _db.transaction(() async {
      final reminders = await _db.reminderDao.getByTaskId(id);
      final changed = await _taskDao.updatePendingIfUnchanged(
        id: id,
        expectedUpdatedAt: expectedUpdatedAt,
        recurrenceSourceTaskId: recurrenceSourceTaskId,
        changes: LocalTasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
      if (changed != 1) return null;
      // This transaction preserves the task if persisted reminder cleanup fails.
      await _db.reminderDao.deleteByTaskId(id);
      final row = await _taskDao.getById(id);
      if (row == null) return null;
      final deleted = localTaskToModel(row);
      await _syncWriter.enqueueOrMerge(
        entityType: _taskEntityType,
        entityId: id,
        operation: _deleteOperation,
        payloadJson: jsonEncode(taskToJson(deleted)),
        now: now,
      );
      SyncLog.info('enqueue task delete: task_id=$id');
      return PendingTaskDeletion(
        notificationIds: reminders.map((reminder) => reminder.notificationId),
      );
    });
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
      recurrenceRule: task.recurrenceRule,
      recurrenceSourceTaskId: task.recurrenceSourceTaskId,
      checklistItems: task.checklistItems,
      createdAt: task.createdAt,
      updatedAt: now,
    );
    await update(updated);
  }

  Future<bool> hasRecurrenceChild(String sourceTaskId) async {
    final existing = await _taskDao.getByRecurrenceSourceTaskId(sourceTaskId);
    return existing != null;
  }

  Future<void> softDelete(String id) async {
    await _taskDao.softDelete(id);
    final deleted = await _taskDao.getById(id);
    if (deleted == null) return;
    final now = DateTime.now();
    await _syncWriter.enqueueOrMerge(
      entityType: _taskEntityType,
      entityId: id,
      operation: _deleteOperation,
      payloadJson: jsonEncode(taskToJson(localTaskToModel(deleted))),
      now: now,
    );
    SyncLog.info('enqueue task delete: task_id=$id');
  }

  static const _taskEntityType = 'task';
  static const _courseEntityType = 'course';
  static const _createOperation = 'create';
  static const _deleteOperation = 'delete';

  Future<Task> _withResolvedCategory(Task task, {required DateTime now}) async {
    final category = TaskCategoryPresets.byName(task.courseName);
    if (category == null && task.courseName.trim().isEmpty) {
      return task;
    }
    if (category == null && task.sharedTaskId != null) {
      return task;
    }
    final course = await _ensureCategoryCourse(
      category ?? TaskCategoryPresets.fallback,
      userId: task.userId,
      now: now,
    );
    return task.copyWith(
      courseId: course.id,
      courseName: course.name,
      updatedAt: task.updatedAt,
    );
  }

  Future<Course> _ensureCategoryCourse(
    TaskCategory category, {
    required String userId,
    required DateTime now,
  }) async {
    final presetId = category.courseIdForUser(userId);
    final existingById = await _db.courseDao.getById(presetId);
    if (existingById != null) {
      return localCourseToModel(existingById);
    }
    final existingByName =
        await _db.courseDao.getByName(category.name, userId: userId);
    if (existingByName != null) {
      return localCourseToModel(existingByName);
    }

    final course = Course(
      id: presetId,
      userId: userId,
      name: category.name,
      colorHex: AppTaskCategoryTokens.colorHex(category.key),
      createdAt: now,
      updatedAt: now,
    );
    await _db.courseDao.insert(courseToCompanion(course));
    await _syncWriter.enqueueOrMerge(
      entityType: _courseEntityType,
      entityId: course.id,
      operation: _createOperation,
      payloadJson: jsonEncode(courseToJson(course)),
      now: now.subtract(const Duration(microseconds: 1)),
    );
    return course;
  }

  DateTime _updatedAtAfter(DateTime candidate, DateTime? previous) {
    if (previous == null ||
        candidate.millisecondsSinceEpoch > previous.millisecondsSinceEpoch) {
      return candidate;
    }
    return previous.add(const Duration(milliseconds: 1));
  }
}

class PendingTaskDeletion {
  const PendingTaskDeletion({required this.notificationIds});

  final Iterable<int> notificationIds;
}
