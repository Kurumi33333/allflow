import 'dart:convert';
import 'dart:async';

import 'package:allflow/core/mappers/shared_task_mapper.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/daos/shared_task_dao.dart';
import 'package:allflow/data/sync/sync_operation_writer.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/shared_task_update_event.dart';
import 'package:allflow/models/space_recent_activity.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

part '_shared_task_repository_reads.dart';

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
  static const _updateEventEntityType = 'shared_task_update_event';

  SharedTaskDao get _dao => _db.sharedTaskDao;
  SyncOperationWriter get _syncWriter =>
      SyncOperationWriter(_db.syncOperationDao);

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
    await recordActivity(
      sharedTaskId: task.id,
      userId: userId,
      changedFields: const ['pulled'],
      now: now,
    );
    return createdTask;
  }

  Future<void> ignoreTask(SharedTask task, {required String userId}) async {
    final now = DateTime.now();
    final changed = await _upsertReceipt(
      sharedTaskId: task.id,
      userId: userId,
      status: 'ignored',
      ignoredAt: now,
    );
    if (!changed) return;
    await recordActivity(
      sharedTaskId: task.id,
      userId: userId,
      changedFields: const ['ignored'],
      now: now,
    );
  }

  Future<void> restoreIgnoredTask(
    SharedTask task, {
    required String userId,
  }) async {
    final changed = await _upsertReceipt(
      sharedTaskId: task.id,
      userId: userId,
      status: 'pending',
      clearIgnoredAt: true,
    );
    if (!changed) return;
    await recordActivity(
      sharedTaskId: task.id,
      userId: userId,
      changedFields: const ['restored'],
    );
  }

  Future<bool> canPublish({
    required String spaceId,
    required String userId,
  }) async {
    final access = await _resolveSpaceAccess(spaceId: spaceId, userId: userId);
    if (access == null) return false;
    if (access.spaceType == 'group') return access.isActiveMember;
    return access.ownsSpace || _isActiveAdmin(access.member);
  }

  Future<bool> canManage({
    required SharedTask task,
    required String userId,
  }) async {
    final access =
        await _resolveSpaceAccess(spaceId: task.spaceId, userId: userId);
    if (access == null) return false;
    if (task.createdBy == userId &&
        (access.member == null || access.isActiveMember)) {
      return true;
    }
    return access.ownsSpace || _isActiveAdmin(access.member);
  }

  Future<_SpaceAccess?> _resolveSpaceAccess({
    required String spaceId,
    required String userId,
  }) async {
    final space = await _db.spaceDao.getById(spaceId);
    if (space == null || space.deletedAt != null) return null;
    final member = await _db.spaceDao.getMemberBySpaceAndUser(
      spaceId: spaceId,
      userId: userId,
    );
    final ownsSpace = space.ownerId == userId;
    return _SpaceAccess(
      spaceType: space.type,
      member: member,
      ownsSpace: ownsSpace,
      isActiveMember: member?.status == 'active' || ownsSpace,
    );
  }

  Future<SharedTask> create(SharedTask task, {required String userId}) async {
    _validateResponsibilityStatus(task);
    if (task.createdBy != userId) {
      throw const SharedTaskPermissionException('不能代替其他用户发布协同任务');
    }
    final allowed = await canPublish(spaceId: task.spaceId, userId: userId);
    if (!allowed) {
      throw const SharedTaskPermissionException('没有权限向该空间发布协同任务');
    }
    final now = DateTime.now();
    final created = task.copyWith(
      id: task.id.isEmpty ? _uuid.v4() : task.id,
      updatedAt: now,
    );
    await _dao.insert(sharedTaskToCompanion(created));
    await _syncWriter.enqueueOrMerge(
      entityType: _sharedTaskEntityType,
      entityId: created.id,
      operation: 'create',
      payloadJson: jsonEncode(sharedTaskToJson(created)),
      now: now,
    );
    await recordActivity(
      sharedTaskId: created.id,
      userId: userId,
      changedFields: const ['created'],
      now: now,
    );
    return created;
  }

  Future<SharedTask> update(SharedTask task, {required String userId}) async {
    final allowed = await canManage(task: task, userId: userId);
    if (!allowed) {
      throw const SharedTaskPermissionException('没有权限管理该协同任务');
    }
    return _persistUpdate(
      task.copyWith(updatedBy: userId, updatedAt: DateTime.now()),
      userId: userId,
    );
  }

  Future<SharedTask> claimTask(
    SharedTask task, {
    required String userId,
  }) async {
    if (task.status == SharedTaskStatus.completed) {
      throw const SharedTaskPermissionException('已完成的任务不能认领');
    }
    if (task.assigneeId != null && task.assigneeId != userId) {
      throw const SharedTaskPermissionException('该任务已由其他成员负责');
    }
    final access = await _resolveSpaceAccess(
      spaceId: task.spaceId,
      userId: userId,
    );
    if (access == null || !access.isActiveMember) {
      throw const SharedTaskPermissionException('只有空间成员可以认领任务');
    }
    return _persistUpdate(
      task.copyWith(
        assigneeId: userId,
        status: SharedTaskStatus.inProgress,
        updatedBy: userId,
        updatedAt: DateTime.now(),
      ),
      userId: userId,
    );
  }

  Future<SharedTask> updateAssignedTaskStatus(
    SharedTask task, {
    required String userId,
    required SharedTaskStatus status,
  }) async {
    if (task.assigneeId != userId || status == SharedTaskStatus.open) {
      throw const SharedTaskPermissionException('只有负责人可以更新跟进状态');
    }
    return _persistUpdate(
      task.copyWith(
        status: status,
        updatedBy: userId,
        updatedAt: DateTime.now(),
      ),
      userId: userId,
    );
  }

  Future<SharedTask> _persistUpdate(
    SharedTask task, {
    required String userId,
  }) async {
    _validateResponsibilityStatus(task);
    final existingRow = await _dao.getById(task.id);
    final existing =
        existingRow == null ? null : localSharedTaskToModel(existingRow);
    final now = _updatedAtAfter(DateTime.now(), existing?.updatedAt);
    final updated = task.copyWith(updatedBy: userId, updatedAt: now);
    await _dao.insert(sharedTaskToCompanion(updated));
    await _syncWriter.enqueueOrMerge(
      entityType: _sharedTaskEntityType,
      entityId: updated.id,
      operation: 'upsert',
      payloadJson: jsonEncode(sharedTaskToJson(updated)),
      now: now,
    );
    final changedFields = _changedFields(existing, updated);
    if (changedFields.isNotEmpty) {
      await recordActivity(
        sharedTaskId: updated.id,
        userId: userId,
        changedFields: changedFields,
        now: now,
      );
    }
    return updated;
  }

  Future<void> softDelete(SharedTask task, {required String userId}) async {
    final allowed = await canManage(task: task, userId: userId);
    if (!allowed) {
      throw const SharedTaskPermissionException('没有权限管理该协同任务');
    }
    final now = DateTime.now();
    final deleted = task.copyWith(
      updatedBy: userId,
      deletedAt: now,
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
    await recordActivity(
      sharedTaskId: task.id,
      userId: userId,
      changedFields: const ['deleted'],
      now: now,
    );
  }

  Stream<List<SharedTaskUpdateEvent>> watchActivityBySpace(String spaceId) {
    return _dao.watchUpdateEventsBySpaceId(spaceId).map(
          (rows) => rows
              .map(localSharedTaskUpdateEventToModel)
              .toList(growable: false),
        );
  }

  Stream<List<SpaceRecentActivity>> watchLatestActivityBySpace() {
    return _dao.watchLatestActivityBySpace().map(
          (rows) => rows
              .map(
                (row) => SpaceRecentActivity(
                  spaceId: row.spaceId,
                  taskTitle: row.taskTitle,
                  event: localSharedTaskUpdateEventToModel(row.event),
                ),
              )
              .toList(growable: false),
        );
  }

  Future<void> recordCompletion({
    required String sharedTaskId,
    required String userId,
  }) async {
    await recordCompletionWithReceipt(
      sharedTaskId: sharedTaskId,
      userId: userId,
    );
  }

  Future<SharedTaskCompletionReceipt?> recordCompletionWithReceipt({
    required String sharedTaskId,
    required String userId,
  }) {
    return _db.transaction(() async {
      final row = await _dao.getById(sharedTaskId);
      if (row != null) {
        final task = localSharedTaskToModel(row);
        if (task.assigneeId == userId &&
            task.status != SharedTaskStatus.completed) {
          final completedAt = DateTime.now();
          final updated = await _updateAssignedStatusIfUnchanged(
            sharedTaskId: task.id,
            expectedUpdatedAt: task.updatedAt,
            expectedStatus: task.status,
            userId: userId,
            status: SharedTaskStatus.completed,
            updatedAt: completedAt,
          );
          if (updated != null) {
            return SharedTaskCompletionReceipt(
              sharedTaskId: updated.id,
              userId: userId,
              previousStatus: task.status,
              completedAt: updated.updatedAt,
            );
          }
        }
      }
      await recordActivity(
        sharedTaskId: sharedTaskId,
        userId: userId,
        changedFields: const ['completed'],
      );
      return null;
    });
  }

  Future<bool> restoreCompletionStatus(
    SharedTaskCompletionReceipt receipt,
  ) {
    return _db.transaction(() async {
      final restored = await _updateAssignedStatusIfUnchanged(
        sharedTaskId: receipt.sharedTaskId,
        expectedUpdatedAt: receipt.completedAt,
        expectedStatus: SharedTaskStatus.completed,
        userId: receipt.userId,
        status: receipt.previousStatus,
        updatedAt: DateTime.now(),
      );
      return restored != null;
    });
  }

  Future<SharedTask?> _updateAssignedStatusIfUnchanged({
    required String sharedTaskId,
    required DateTime expectedUpdatedAt,
    required SharedTaskStatus expectedStatus,
    required String userId,
    required SharedTaskStatus status,
    required DateTime updatedAt,
  }) async {
    final effectiveUpdatedAt = _updatedAtAfter(
      updatedAt,
      expectedUpdatedAt,
    );
    final changed = await _dao.updateAssignedStatusIfUnchanged(
      id: sharedTaskId,
      assigneeId: userId,
      expectedUpdatedAt: expectedUpdatedAt,
      expectedStatus: expectedStatus.value,
      status: status.value,
      updatedBy: userId,
      updatedAt: effectiveUpdatedAt,
    );
    if (changed != 1) return null;
    final row = await _dao.getById(sharedTaskId);
    if (row == null) return null;
    final updated = localSharedTaskToModel(row);
    await _syncWriter.enqueueOrMerge(
      entityType: _sharedTaskEntityType,
      entityId: updated.id,
      operation: 'upsert',
      payloadJson: jsonEncode(sharedTaskToJson(updated)),
      now: effectiveUpdatedAt,
    );
    await recordActivity(
      sharedTaskId: updated.id,
      userId: userId,
      changedFields: const ['status'],
      now: effectiveUpdatedAt,
    );
    return updated;
  }

  Future<void> recordActivity({
    required String sharedTaskId,
    required String userId,
    required List<String> changedFields,
    DateTime? now,
  }) async {
    if (changedFields.isEmpty) return;
    final createdAt = now ?? DateTime.now();
    final event = SharedTaskUpdateEvent(
      id: _uuid.v4(),
      sharedTaskId: sharedTaskId,
      updatedBy: userId,
      changedFields: changedFields,
      createdAt: createdAt,
    );
    await _dao.upsertUpdateEvent(sharedTaskUpdateEventToCompanion(event));
    await _syncWriter.enqueueOrMerge(
      entityType: _updateEventEntityType,
      entityId: event.id,
      operation: 'create',
      payloadJson: jsonEncode(sharedTaskUpdateEventToJson(event)),
      now: createdAt,
    );
  }

  Future<bool> _upsertReceipt({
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
    final nextPersonalTaskId = personalTaskId ?? existing?.personalTaskId;
    final nextPulledAt = pulledAt ?? existing?.pulledAt;
    final nextIgnoredAt = clearIgnoredAt
        ? null
        : status == existing?.status && ignoredAt != null
            ? existing?.ignoredAt
            : ignoredAt ?? existing?.ignoredAt;
    final changed = existing == null ||
        existing.status != status ||
        existing.personalTaskId != nextPersonalTaskId ||
        existing.pulledAt != nextPulledAt ||
        existing.ignoredAt != nextIgnoredAt;
    if (!changed) return false;

    final receipt = LocalSharedTaskReceiptsCompanion.insert(
      id: existing?.id ?? _uuid.v4(),
      sharedTaskId: sharedTaskId,
      userId: userId,
      status: Value(status),
      personalTaskId: Value(nextPersonalTaskId),
      pulledAt: Value(nextPulledAt),
      ignoredAt: Value(nextIgnoredAt),
    );
    await _dao.insertReceipt(receipt);
    final saved = await _dao.getReceiptByTaskAndUser(
      sharedTaskId: sharedTaskId,
      userId: userId,
    );
    if (saved == null) return false;
    await _syncWriter.enqueueOrMerge(
      entityType: _receiptEntityType,
      entityId: saved.id,
      operation: 'upsert',
      payloadJson: jsonEncode(sharedTaskReceiptToJson(saved)),
      now: now,
    );
    return true;
  }

  bool _isActiveAdmin(LocalSpaceMember? member) {
    return member?.status == 'active' && _isAdminRole(member?.role);
  }

  bool _isAdminRole(String? role) => role == 'owner' || role == 'admin';

  List<String> _changedFields(SharedTask? before, SharedTask after) {
    if (before == null) return const ['updated'];
    final fields = <String>[];
    if (before.title != after.title) fields.add('title');
    if (before.dueAt != after.dueAt) fields.add('due_at');
    if (before.isImportant != after.isImportant) fields.add('important');
    if ((before.note ?? '') != (after.note ?? '')) fields.add('note');
    if (before.assigneeId != after.assigneeId) fields.add('assignee_id');
    if (before.status != after.status) fields.add('status');
    if ((before.sourceText ?? '') != (after.sourceText ?? '')) {
      fields.add('source');
    }
    return fields;
  }

  void _validateResponsibilityStatus(SharedTask task) {
    if (task.status == SharedTaskStatus.open && task.assigneeId != null) {
      throw ArgumentError('待认领的协同任务不能保留负责人');
    }
    if (task.status == SharedTaskStatus.inProgress && task.assigneeId == null) {
      throw ArgumentError('进行中的协同任务必须指定负责人');
    }
  }

  DateTime _updatedAtAfter(DateTime candidate, DateTime? previous) {
    if (previous == null ||
        candidate.millisecondsSinceEpoch > previous.millisecondsSinceEpoch) {
      return candidate;
    }
    return previous.add(const Duration(milliseconds: 1));
  }
}

class _SpaceAccess {
  const _SpaceAccess({
    required this.spaceType,
    required this.member,
    required this.ownsSpace,
    required this.isActiveMember,
  });

  final String spaceType;
  final LocalSpaceMember? member;
  final bool ownsSpace;
  final bool isActiveMember;
}

class SharedTaskCompletionReceipt {
  const SharedTaskCompletionReceipt({
    required this.sharedTaskId,
    required this.userId,
    required this.previousStatus,
    required this.completedAt,
  });

  final String sharedTaskId;
  final String userId;
  final SharedTaskStatus previousStatus;
  final DateTime completedAt;
}
