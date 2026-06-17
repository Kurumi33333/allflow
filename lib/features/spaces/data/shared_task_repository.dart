import 'dart:convert';
import 'dart:async';

import 'package:allflow/core/mappers/shared_task_mapper.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/daos/shared_task_dao.dart';
import 'package:allflow/data/sync/sync_operation_writer.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class SharedTaskPermissionException implements Exception {
  const SharedTaskPermissionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SharedTaskRepository {
  SharedTaskRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();
  static const _sharedTaskEntityType = 'shared_task';
  static const _receiptEntityType = 'shared_task_receipt';

  SharedTaskDao get _dao => _db.sharedTaskDao;
  SyncOperationWriter get _syncWriter =>
      SyncOperationWriter(_db.syncOperationDao);

  Future<List<SharedTask>> getVisible({required String userId}) async {
    final tasks = await _dao.getAll();
    final receipts = await _dao.getReceiptsByUser(userId);
    return _filterAccessibleTasks(
      _visibleTasks(tasks: tasks, receipts: receipts),
      userId: userId,
    );
  }

  Stream<List<SharedTask>> watchVisible({required String userId}) {
    return _watchForUser(
      userId: userId,
      project: _visibleTasks,
    ).asyncMap((tasks) => _filterAccessibleTasks(tasks, userId: userId));
  }

  Future<List<SharedTask>> getIgnored({required String userId}) async {
    final tasks = await _dao.getAll();
    final receipts = await _dao.getReceiptsByUser(userId);
    return _filterAccessibleTasks(
      _ignoredTasks(tasks: tasks, receipts: receipts),
      userId: userId,
    );
  }

  Stream<List<SharedTask>> watchIgnored({required String userId}) {
    return _watchForUser(
      userId: userId,
      project: _ignoredTasks,
    ).asyncMap((tasks) => _filterAccessibleTasks(tasks, userId: userId));
  }

  Future<List<SharedTask>> getVisibleBySpace({
    required String spaceId,
    required String userId,
  }) async {
    final tasks = await _dao.getBySpaceId(spaceId);
    final receipts = await _dao.getReceiptsByUser(userId);
    return _filterAccessibleTasks(
      _visibleTasks(tasks: tasks, receipts: receipts),
      userId: userId,
    );
  }

  Stream<List<SharedTask>> watchVisibleBySpace({
    required String spaceId,
    required String userId,
  }) {
    return _watchForUser(
      userId: userId,
      spaceId: spaceId,
      project: _visibleTasks,
    ).asyncMap((tasks) => _filterAccessibleTasks(tasks, userId: userId));
  }

  Future<List<SharedTask>> getIgnoredBySpace({
    required String spaceId,
    required String userId,
  }) async {
    final tasks = await _dao.getBySpaceId(spaceId);
    final receipts = await _dao.getReceiptsByUser(userId);
    return _filterAccessibleTasks(
      _ignoredTasks(tasks: tasks, receipts: receipts),
      userId: userId,
    );
  }

  Stream<List<SharedTask>> watchIgnoredBySpace({
    required String spaceId,
    required String userId,
  }) {
    return _watchForUser(
      userId: userId,
      spaceId: spaceId,
      project: _ignoredTasks,
    ).asyncMap((tasks) => _filterAccessibleTasks(tasks, userId: userId));
  }

  List<SharedTask> _visibleTasks({
    required List<LocalSharedTask> tasks,
    required List<LocalSharedTaskReceipt> receipts,
  }) {
    final hiddenIds = receipts
        .where((receipt) => receipt.status != 'pending')
        .map((receipt) => receipt.sharedTaskId)
        .toSet();
    return tasks
        .where((task) => !hiddenIds.contains(task.id))
        .map(localSharedTaskToModel)
        .toList();
  }

  List<SharedTask> _ignoredTasks({
    required List<LocalSharedTask> tasks,
    required List<LocalSharedTaskReceipt> receipts,
  }) {
    final ignoredIds = receipts
        .where((receipt) => receipt.status == 'ignored')
        .map((receipt) => receipt.sharedTaskId)
        .toSet();
    return tasks
        .where((task) => ignoredIds.contains(task.id))
        .map(localSharedTaskToModel)
        .toList();
  }

  Stream<List<SharedTask>> _watchForUser({
    required String userId,
    String? spaceId,
    required List<SharedTask> Function({
      required List<LocalSharedTask> tasks,
      required List<LocalSharedTaskReceipt> receipts,
    }) project,
  }) {
    late List<LocalSharedTask> latestTasks;
    late List<LocalSharedTaskReceipt> latestReceipts;
    var hasTasks = false;
    var hasReceipts = false;

    final controller = StreamController<List<SharedTask>>();
    late StreamSubscription<List<LocalSharedTask>> taskSub;
    late StreamSubscription<List<LocalSharedTaskReceipt>> receiptSub;

    void emitIfReady() {
      if (!hasTasks || !hasReceipts) return;
      controller.add(
        project(
          tasks: latestTasks,
          receipts: latestReceipts,
        ),
      );
    }

    controller.onListen = () {
      final taskStream =
          spaceId == null ? _dao.watchAll() : _dao.watchBySpaceId(spaceId);
      taskSub = taskStream.listen(
        (tasks) {
          latestTasks = tasks;
          hasTasks = true;
          emitIfReady();
        },
        onError: controller.addError,
      );
      receiptSub = _dao.watchReceiptsByUser(userId).listen(
        (receipts) {
          latestReceipts = receipts;
          hasReceipts = true;
          emitIfReady();
        },
        onError: controller.addError,
      );
    };
    controller.onCancel = () async {
      await taskSub.cancel();
      await receiptSub.cancel();
    };

    return controller.stream;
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

    final createdTask = await TaskRepository(_db).create(personalTask);
    await _upsertReceipt(
      sharedTaskId: task.id,
      userId: userId,
      status: 'pulled',
      personalTaskId: createdTask.id,
      pulledAt: now,
    );
    return createdTask;
  }

  Future<void> ignoreTask(SharedTask task, {required String userId}) async {
    final now = DateTime.now();
    await _upsertReceipt(
      sharedTaskId: task.id,
      userId: userId,
      status: 'ignored',
      ignoredAt: now,
    );
  }

  Future<void> restoreIgnoredTask(
    SharedTask task, {
    required String userId,
  }) async {
    await _upsertReceipt(
      sharedTaskId: task.id,
      userId: userId,
      status: 'pending',
      clearIgnoredAt: true,
    );
  }

  Future<bool> canPublish({
    required String spaceId,
    required String userId,
  }) async {
    final space = await _db.spaceDao.getById(spaceId);
    if (space == null || space.deletedAt != null) return false;
    final member = await _db.spaceDao.getMemberBySpaceAndUser(
      spaceId: spaceId,
      userId: userId,
    );
    final ownsSpace = space.ownerId == userId;
    final isActiveMember = member?.status == 'active' || ownsSpace;
    if (space.type == 'group') return isActiveMember;
    return ownsSpace || _isActiveAdmin(member);
  }

  Future<bool> canManage({
    required SharedTask task,
    required String userId,
  }) async {
    final space = await _db.spaceDao.getById(task.spaceId);
    if (space == null || space.deletedAt != null) return false;
    final member = await _db.spaceDao.getMemberBySpaceAndUser(
      spaceId: task.spaceId,
      userId: userId,
    );
    final ownsSpace = space.ownerId == userId;
    final isActiveMember = member?.status == 'active' || ownsSpace;
    if (task.createdBy == userId && (member == null || isActiveMember)) {
      return true;
    }
    return ownsSpace || _isActiveAdmin(member);
  }

  Future<SharedTask> create(SharedTask task, {required String userId}) async {
    if (task.createdBy != userId) {
      throw const SharedTaskPermissionException('不能代替其他用户发布协同任务');
    }
    final allowed = await canPublish(spaceId: task.spaceId, userId: userId);
    if (!allowed) {
      throw const SharedTaskPermissionException('没有权限向该空间发布协同任务');
    }
    final id = task.id.isEmpty ? _uuid.v4() : task.id;
    final now = DateTime.now();
    final created = SharedTask(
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
    final entry = sharedTaskToCompanion(created);
    await _dao.insert(entry);
    await _syncWriter.enqueueOrMerge(
      entityType: _sharedTaskEntityType,
      entityId: created.id,
      operation: 'create',
      payloadJson: jsonEncode(sharedTaskToJson(created)),
      now: now,
    );
    return created;
  }

  Future<SharedTask> update(SharedTask task, {required String userId}) async {
    final allowed = await canManage(task: task, userId: userId);
    if (!allowed) {
      throw const SharedTaskPermissionException('没有权限管理该协同任务');
    }
    final now = DateTime.now();
    final updated = SharedTask(
      id: task.id,
      title: task.title,
      spaceId: task.spaceId,
      spaceName: task.spaceName,
      dueAt: task.dueAt,
      isImportant: task.isImportant,
      note: task.note,
      sourceText: task.sourceText,
      sourceVisible: task.sourceVisible,
      createdBy: task.createdBy,
      updatedBy: userId,
      pulledCount: task.pulledCount,
      postedBy: task.postedBy,
      deletedAt: task.deletedAt,
      createdAt: task.createdAt,
      updatedAt: now,
    );
    await _dao.insert(sharedTaskToCompanion(updated));
    await _syncWriter.enqueueOrMerge(
      entityType: _sharedTaskEntityType,
      entityId: updated.id,
      operation: 'upsert',
      payloadJson: jsonEncode(sharedTaskToJson(updated)),
      now: now,
    );
    return updated;
  }

  Future<void> softDelete(SharedTask task, {required String userId}) async {
    final allowed = await canManage(task: task, userId: userId);
    if (!allowed) {
      throw const SharedTaskPermissionException('没有权限管理该协同任务');
    }
    final now = DateTime.now();
    final deleted = SharedTask(
      id: task.id,
      title: task.title,
      spaceId: task.spaceId,
      spaceName: task.spaceName,
      dueAt: task.dueAt,
      isImportant: task.isImportant,
      note: task.note,
      sourceText: task.sourceText,
      sourceVisible: task.sourceVisible,
      createdBy: task.createdBy,
      updatedBy: userId,
      pulledCount: task.pulledCount,
      postedBy: task.postedBy,
      deletedAt: now,
      createdAt: task.createdAt,
      updatedAt: now,
    );
    await _dao.insert(sharedTaskToCompanion(deleted));
    await _syncWriter.enqueueOrMerge(
      entityType: _sharedTaskEntityType,
      entityId: task.id,
      operation: 'delete',
      payloadJson: jsonEncode(<String, dynamic>{'id': task.id}),
      now: now,
    );
  }

  Future<void> _upsertReceipt({
    required String sharedTaskId,
    required String userId,
    required String status,
    String? personalTaskId,
    DateTime? pulledAt,
    DateTime? ignoredAt,
    bool clearIgnoredAt = false,
  }) async {
    final now = DateTime.now();
    final existing = await _dao.getReceiptByTaskAndUser(
      sharedTaskId: sharedTaskId,
      userId: userId,
    );
    final receipt = LocalSharedTaskReceiptsCompanion.insert(
      id: existing?.id ?? _uuid.v4(),
      sharedTaskId: sharedTaskId,
      userId: userId,
      status: Value(status),
      personalTaskId: Value(personalTaskId ?? existing?.personalTaskId),
      pulledAt: Value(pulledAt ?? existing?.pulledAt),
      ignoredAt: clearIgnoredAt
          ? const Value(null)
          : Value(ignoredAt ?? existing?.ignoredAt),
    );
    await _dao.insertReceipt(receipt);
    final saved = await _dao.getReceiptByTaskAndUser(
      sharedTaskId: sharedTaskId,
      userId: userId,
    );
    if (saved == null) return;
    await _syncWriter.enqueueOrMerge(
      entityType: _receiptEntityType,
      entityId: saved.id,
      operation: 'upsert',
      payloadJson: jsonEncode(sharedTaskReceiptToJson(saved)),
      now: now,
    );
  }

  bool _isActiveAdmin(LocalSpaceMember? member) {
    return member?.status == 'active' && _isAdminRole(member?.role);
  }

  bool _isAdminRole(String? role) => role == 'owner' || role == 'admin';

  Future<List<SharedTask>> _filterAccessibleTasks(
    List<SharedTask> tasks, {
    required String userId,
  }) async {
    if (tasks.isEmpty) return const [];
    final taskSpaceIds = tasks.map((task) => task.spaceId).toSet();
    final spaces = await _db.spaceDao.getAll();
    final spacesById = {
      for (final space in spaces)
        if (taskSpaceIds.contains(space.id)) space.id: space,
    };
    final activeMemberships = await _db.spaceDao.getActiveMembers();
    final activeSpaceIdsForUser = {
      for (final member in activeMemberships)
        if (member.userId == userId) member.spaceId,
    };
    final visible = <SharedTask>[];
    for (final task in tasks) {
      final space = spacesById[task.spaceId];
      if (space == null) continue;
      if (space.ownerId == userId) {
        visible.add(task);
        continue;
      }
      if (activeSpaceIdsForUser.contains(task.spaceId)) {
        visible.add(task);
      }
    }
    return visible;
  }
}
