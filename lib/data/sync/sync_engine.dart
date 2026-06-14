import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:allflow/core/mappers/task_mapper.dart';
import 'package:allflow/core/mappers/space_mapper.dart';
import 'package:allflow/core/mappers/shared_task_mapper.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/sync/sync_queue.dart';
import 'package:allflow/data/sync/sync_cursor_store.dart';
import 'package:allflow/data/sync/conflict_resolver.dart';
import 'package:allflow/data/sync/sync_log.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/data/remote/supabase_task_crud_client.dart';
import 'package:allflow/data/remote/supabase_course_client.dart';
import 'package:allflow/data/remote/supabase_shared_task_client.dart';
import 'package:allflow/data/remote/supabase_space_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class SyncEngine {
  SyncEngine({
    required AppDatabase db,
    SupabaseClient? supabase,
    SupabaseTaskCrudClient? taskClient,
    SupabaseCourseClient? courseClient,
    SupabaseSharedTaskClient? sharedTaskClient,
    SupabaseSpaceClient? spaceClient,
    SyncCursorStore? cursorStore,
    SharedPreferences? sharedPreferences,
    String? Function()? currentUserIdProvider,
  })  : _queue = SyncQueue(db),
        _conflictResolver = ConflictResolver(),
        _taskClient = taskClient ?? SupabaseTaskCrudClient(supabase!),
        _courseClient = courseClient ?? SupabaseCourseClient(supabase!),
        _sharedTaskClient =
            sharedTaskClient ?? SupabaseSharedTaskClient(supabase!),
        _spaceClient = spaceClient ?? SupabaseSpaceClient(supabase!),
        _cursorStore = cursorStore ?? SyncCursorStore(sharedPreferences!),
        _currentUserIdProvider =
            currentUserIdProvider ?? (() => supabase?.auth.currentUser?.id),
        _db = db;

  final AppDatabase _db;
  final SyncQueue _queue;
  final ConflictResolver _conflictResolver;
  final SupabaseTaskCrudClient _taskClient;
  final SupabaseCourseClient _courseClient;
  final SupabaseSharedTaskClient _sharedTaskClient;
  final SupabaseSpaceClient _spaceClient;
  final SyncCursorStore _cursorStore;
  final String? Function() _currentUserIdProvider;

  static const _maxRetries = 5;
  static const _epoch = 0;

  bool _isSyncing = false;
  bool _isPulling = false;
  final ValueNotifier<SyncRuntimeStatus> runtimeStatus =
      ValueNotifier(const SyncRuntimeStatus.idle());

  Future<void> pushIfNeeded() async {
    if (_isSyncing) {
      SyncLog.info('push skipped: already syncing');
      return;
    }
    final pendingCount = await _queue.pendingCount;
    if (pendingCount == 0) {
      SyncLog.info('push skipped: queue empty');
      return;
    }
    await push();
  }

  /// Process all pending sync operations.
  Future<void> push() async {
    if (_isSyncing) {
      SyncLog.info('push skipped: already syncing');
      return;
    }
    _isSyncing = true;
    try {
      final ops = await _queue.getPendingOps();
      SyncLog.info('push start: pending_ops=${ops.length}');
      if (ops.isEmpty) {
        return;
      }
      var completed = 0;
      _setStatus(
        SyncRuntimeStatus(
          phase: SyncPhase.pushing,
          completed: completed,
          total: ops.length,
        ),
      );
      for (final op in ops) {
        if (op.retryCount >= _maxRetries) {
          await _queue.dropOp(op.id);
          SyncLog.error(
            'push op dropped after max retries: id=${op.id}',
            op.lastError ?? 'unknown',
          );
          completed += 1;
          _setStatus(
            runtimeStatus.value.copyWith(
              completed: completed,
            ),
          );
          continue;
        }
        try {
          SyncLog.info(
            'push op start: id=${op.id} type=${op.entityType} action=${op.operation} retry=${op.retryCount}',
          );
          await _processOp(op);
          await _queue.markSuccess(op.id);
          SyncLog.info('push op success: id=${op.id}');
        } catch (e) {
          await _queue.markFailed(op.id, e.toString());
          SyncLog.error('push op failed: id=${op.id}', e);
        } finally {
          completed += 1;
          _setStatus(
            runtimeStatus.value.copyWith(
              completed: completed,
            ),
          );
        }
      }
      SyncLog.info('push done');
    } catch (e, st) {
      SyncLog.error('push aborted', e, st);
      rethrow;
    } finally {
      _isSyncing = false;
      _setStatus(const SyncRuntimeStatus.idle());
    }
  }

  Future<void> clearQueue() => _queue.clearAll();

  Future<void> forceFullSync() {
    return pullFromRemote(
      since: DateTime.fromMillisecondsSinceEpoch(_epoch),
    );
  }

  Future<void> _processOp(SyncOperation op) async {
    final payload = await _resolvePayload(op);

    switch (op.entityType) {
      case 'task':
        if (op.operation == 'delete') {
          final deletePayload = await _taskDeletePayload(op, payload);
          await _taskClient.softDelete(
            op.entityId,
            deletedAt: _parseRemoteDate(deletePayload?['deleted_at']),
          );
        } else {
          await _taskClient.upsert(payload);
        }
        break;
      case 'course':
        if (op.operation == 'delete') {
          await _courseClient.softDelete(op.entityId);
        } else {
          await _courseClient.upsert(payload);
        }
        break;
      case 'shared_task':
        if (op.operation == 'delete') {
          await _sharedTaskClient.softDelete(op.entityId);
        } else {
          await _sharedTaskClient.upsert(payload);
        }
        break;
      case 'space':
        if (op.operation == 'delete') {
          await _spaceClient.softDelete(op.entityId);
        } else {
          await _spaceClient.upsert(payload);
        }
        break;
      case 'space_member':
        await _spaceClient.upsertMember(payload);
        break;
      case 'space_owner_transfer':
        await _spaceClient.transferOwnership(
          spaceId: payload['space_id'] as String,
          newOwnerUserId: payload['new_owner_user_id'] as String,
        );
        break;
      case 'shared_task_receipt':
        await _sharedTaskClient.upsertReceipt(payload);
        break;
    }
  }

  Future<Map<String, dynamic>?> _taskDeletePayload(
    SyncOperation op,
    Map<String, dynamic> payload,
  ) async {
    if (payload.containsKey('user_id') && payload.containsKey('deleted_at')) {
      return payload;
    }
    final local = await _db.taskDao.getById(op.entityId);
    if (local?.deletedAt == null) {
      return null;
    }
    return taskToJson(localTaskToModel(local!));
  }

  Future<Map<String, dynamic>> _resolvePayload(SyncOperation op) async {
    try {
      return jsonDecode(op.payloadJson) as Map<String, dynamic>;
    } catch (e) {
      SyncLog.error('payload decode failed: id=${op.id}', e);
      if (op.entityType == 'task') {
        if (op.operation == 'delete') {
          SyncLog.info('payload fallback delete: entity_id=${op.entityId}');
          return <String, dynamic>{'id': op.entityId};
        }
        final local = await _db.taskDao.getById(op.entityId);
        if (local != null) {
          SyncLog.info(
              'payload fallback local task hit: entity_id=${op.entityId}');
          return taskToJson(localTaskToModel(local));
        }
      }
      rethrow;
    }
  }

  /// Pull remote changes into local DB.
  /// Called on login, pull-to-refresh, or after network recovery.
  ///
  /// 性能要点：
  /// - 每个实体的写库循环包在 `transaction` 内，Drift 仅在事务结束发一次 stream emit；
  ///   避免逐条写触发 N 次 UI rebuild。
  /// - 进度状态只在阶段切换时 emit（开始拉、完成 tasks、完成 courses、idle），
  ///   不再每条数据都打一次 banner。
  Future<void> pullFromRemote({DateTime? since}) async {
    if (_isPulling) {
      SyncLog.info('pull skipped: already pulling');
      return;
    }
    _isPulling = true;
    final pullStartedAt = DateTime.now().toUtc();
    final userId = _currentUserIdProvider();
    final taskSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'task',
    );
    final courseSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'course',
    );
    final spaceSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'space',
    );
    final spaceMemberSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'space_member',
    );
    final sharedTaskSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'shared_task',
    );
    final updateEventSinceDate = _resolveSince(
      explicitSince: since,
      userId: userId,
      entityType: 'shared_task_update_event',
    );
    SyncLog.info(
      'pull start: taskSince=${taskSinceDate.toIso8601String()} courseSince=${courseSinceDate.toIso8601String()}',
    );
    _setStatus(const SyncRuntimeStatus(phase: SyncPhase.pulling));
    try {
      // Tasks: 网络拉取在事务外，写库在事务内。
      final remoteTasks = await _taskClient.fetchSince(taskSinceDate);
      var insertedTasks = 0;
      var updatedTasks = 0;
      await _db.transaction(() async {
        for (final remote in remoteTasks) {
          final id = remote['id'] as String;
          final pendingDelete =
              await _db.syncOperationDao.findLatestPendingForEntity(
            entityType: 'task',
            entityId: id,
            operation: 'delete',
          );
          if (pendingDelete != null) {
            continue;
          }
          final local = await _db.taskDao.getById(id);
          if (local == null) {
            await _db.taskDao.insert(_taskFromRemote(remote));
            insertedTasks += 1;
          } else if (_conflictResolver.remoteWins(
            local: {'updated_at': local.updatedAt.toIso8601String()},
            remote: {'updated_at': remote['updated_at'] as String},
          )) {
            await _db.taskDao.updateRow(_taskFromRemote(remote));
            updatedTasks += 1;
          }
        }
      });
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'task',
        remoteRows: remoteTasks,
        fallback: pullStartedAt,
      );
      SyncLog.info(
        'pull tasks done: fetched=${remoteTasks.length} inserted=$insertedTasks updated=$updatedTasks',
      );
      _setStatus(
        SyncRuntimeStatus(
          phase: SyncPhase.pulling,
          completed: remoteTasks.length,
          total: remoteTasks.length,
        ),
      );

      // Courses: 同上。
      final remoteCourses = await _courseClient.fetchSince(courseSinceDate);
      var insertedCourses = 0;
      var updatedCourses = 0;
      await _db.transaction(() async {
        for (final remote in remoteCourses) {
          final local = await _db.courseDao.getById(remote['id'] as String);
          if (local == null) {
            await _db.courseDao.insert(_courseFromRemote(remote));
            insertedCourses += 1;
          } else if (_conflictResolver.remoteWins(
            local: {'updated_at': local.updatedAt.toIso8601String()},
            remote: {'updated_at': remote['updated_at'] as String},
          )) {
            await _db.courseDao.updateRow(_courseFromRemote(remote));
            updatedCourses += 1;
          }
        }
      });
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'course',
        remoteRows: remoteCourses,
        fallback: pullStartedAt,
      );
      SyncLog.info(
        'pull courses done: fetched=${remoteCourses.length} inserted=$insertedCourses updated=$updatedCourses',
      );

      final remoteSpaces = await _spaceClient.fetchSince(spaceSinceDate);
      await _db.transaction(() async {
        for (final remote in remoteSpaces) {
          await _db.spaceDao.insert(spaceFromRemote(remote));
          final members = remote['space_members'];
          if (members is List) {
            for (final member in members) {
              await _db.spaceDao.upsertMember(
                spaceMemberFromRemote(Map<String, dynamic>.from(member as Map)),
              );
            }
          }
        }
      });
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'space',
        remoteRows: remoteSpaces,
        fallback: pullStartedAt,
      );

      final remoteMembers =
          await _spaceClient.fetchMembersSince(spaceMemberSinceDate);
      await _db.transaction(() async {
        for (final remote in remoteMembers) {
          await _db.spaceDao.upsertMember(spaceMemberFromRemote(remote));
        }
      });
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'space_member',
        remoteRows: remoteMembers,
        fallback: pullStartedAt,
      );

      final remoteSharedTasks =
          await _sharedTaskClient.fetchSince(sharedTaskSinceDate);
      await _db.transaction(() async {
        for (final remote in remoteSharedTasks) {
          await _db.sharedTaskDao.insert(sharedTaskFromRemote(remote));
        }
      });
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'shared_task',
        remoteRows: remoteSharedTasks,
        fallback: pullStartedAt,
      );

      if (userId != null) {
        final remoteReceipts =
            await _sharedTaskClient.fetchReceiptsForUser(userId);
        await _db.transaction(() async {
          for (final remote in remoteReceipts) {
            await _db.sharedTaskDao.insertReceipt(
              sharedTaskReceiptFromRemote(remote),
            );
          }
        });
      }

      final remoteUpdateEvents =
          await _sharedTaskClient.fetchUpdateEventsSince(updateEventSinceDate);
      await _db.transaction(() async {
        for (final remote in remoteUpdateEvents) {
          await _db.sharedTaskDao.upsertUpdateEvent(
            sharedTaskUpdateEventFromRemote(remote),
          );
        }
      });
      await _writeCursorIfPossible(
        userId: userId,
        entityType: 'shared_task_update_event',
        remoteRows: remoteUpdateEvents,
        fallback: pullStartedAt,
        updatedAtField: 'created_at',
      );
    } finally {
      _isPulling = false;
      _setStatus(const SyncRuntimeStatus.idle());
    }
  }

  void _setStatus(SyncRuntimeStatus status) {
    if (runtimeStatus.value == status) return;
    runtimeStatus.value = status;
  }

  void dispose() {
    runtimeStatus.dispose();
  }

  DateTime _resolveSince({
    required DateTime? explicitSince,
    required String? userId,
    required String entityType,
  }) {
    if (explicitSince != null) {
      return explicitSince;
    }
    if (userId != null) {
      final stored = _cursorStore.readCursor(
        userId: userId,
        entityType: entityType,
      );
      if (stored != null) {
        return stored;
      }
    }
    return DateTime.fromMillisecondsSinceEpoch(_epoch);
  }

  Future<void> _writeCursorIfPossible({
    required String? userId,
    required String entityType,
    required List<Map<String, dynamic>> remoteRows,
    required DateTime fallback,
    String updatedAtField = 'updated_at',
  }) async {
    if (userId == null) {
      return;
    }
    DateTime? maxUpdatedAt;
    for (final row in remoteRows) {
      final raw = row[updatedAtField];
      if (raw is! String) {
        continue;
      }
      final parsed = DateTime.parse(raw);
      if (maxUpdatedAt == null || parsed.isAfter(maxUpdatedAt)) {
        maxUpdatedAt = parsed;
      }
    }
    await _cursorStore.writeCursor(
      userId: userId,
      entityType: entityType,
      value: maxUpdatedAt ?? fallback,
    );
  }

  LocalTasksCompanion _taskFromRemote(Map<String, dynamic> r) {
    return LocalTasksCompanion(
      id: Value(r['id'] as String),
      userId: Value(r['user_id'] as String),
      title: Value(r['title'] as String),
      dueAt: Value(_parseRemoteDate(r['due_at']) ?? DateTime.now()),
      courseId: Value(r['course_id'] as String?),
      courseName: const Value(''),
      isImportant: Value(r['is_important'] as bool? ?? false),
      isCompleted: Value(r['status'] == 'completed'),
      status: Value(r['status'] as String? ?? 'pending'),
      completedAt: Value(_parseRemoteDate(r['completed_at'])),
      note: Value(r['note'] as String?),
      sourceId: Value(r['source_id'] as String?),
      sharedTaskId: Value(r['shared_task_id'] as String?),
      spaceId: Value(r['space_id'] as String?),
      deletedAt: Value(_parseRemoteDate(r['deleted_at'])),
      createdAt: Value(_parseRemoteDate(r['created_at']) ?? DateTime.now()),
      updatedAt: Value(_parseRemoteDate(r['updated_at']) ?? DateTime.now()),
    );
  }

  LocalCoursesCompanion _courseFromRemote(Map<String, dynamic> r) {
    return LocalCoursesCompanion(
      id: Value(r['id'] as String),
      userId: Value(r['user_id'] as String),
      name: Value(r['name'] as String),
      colorHex: Value(r['color'] as String? ?? '#5D5FEF'),
      deletedAt: Value(_parseRemoteDate(r['deleted_at'])),
      createdAt: Value(_parseRemoteDate(r['created_at']) ?? DateTime.now()),
      updatedAt: Value(_parseRemoteDate(r['updated_at']) ?? DateTime.now()),
    );
  }

  DateTime? _parseRemoteDate(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return null;
    return DateTime.parse(raw).toLocal();
  }

  Future<void> repairUnsyncedSpaces() async {
    final spaces = await _db.spaceDao.getAll();
    if (spaces.isEmpty) return;
    final now = DateTime.now();
    var enqueued = 0;
    for (final space in spaces) {
      final pending = await _db.syncOperationDao.getPendingForEntity(
        entityType: 'space',
        entityId: space.id,
      );
      if (pending.isNotEmpty) continue;
      final model = localSpaceToModel(space);
      await _db.syncOperationDao.enqueue(
        SyncOperationsCompanion.insert(
          id: const Uuid().v4(),
          entityType: 'space',
          entityId: space.id,
          operation: 'create',
          payloadJson: jsonEncode(spaceToJson(model)),
          createdAt: now,
          updatedAt: now,
        ),
      );
      enqueued += 1;
    }
    final members = await _db.spaceDao.getAllMembers();
    for (final member in members) {
      final pending = await _db.syncOperationDao.getPendingForEntity(
        entityType: 'space_member',
        entityId: member.id,
      );
      if (pending.isNotEmpty) continue;
      await _db.syncOperationDao.enqueue(
        SyncOperationsCompanion.insert(
          id: const Uuid().v4(),
          entityType: 'space_member',
          entityId: member.id,
          operation: 'create',
          payloadJson: jsonEncode(spaceMemberToJson(member)),
          createdAt: now,
          updatedAt: now,
        ),
      );
      enqueued += 1;
    }
    if (enqueued > 0) {
      SyncLog.info('repair: re-enqueued $enqueued space/member ops');
    }
  }
}
