import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:allflow/core/mappers/task_mapper.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/sync/sync_queue.dart';
import 'package:allflow/data/sync/conflict_resolver.dart';
import 'package:allflow/data/sync/sync_log.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/data/remote/supabase_task_crud_client.dart';
import 'package:allflow/data/remote/supabase_course_client.dart';
import 'package:allflow/data/remote/supabase_shared_task_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SyncEngine {
  SyncEngine({
    required AppDatabase db,
    required SupabaseClient supabase,
  })  : _queue = SyncQueue(db),
        _conflictResolver = ConflictResolver(),
        _taskClient = SupabaseTaskCrudClient(supabase),
        _courseClient = SupabaseCourseClient(supabase),
        _sharedTaskClient = SupabaseSharedTaskClient(supabase),
        _db = db;

  final AppDatabase _db;
  final SyncQueue _queue;
  final ConflictResolver _conflictResolver;
  final SupabaseTaskCrudClient _taskClient;
  final SupabaseCourseClient _courseClient;
  final SupabaseSharedTaskClient _sharedTaskClient;

  static const _maxRetries = 5;

  bool _isSyncing = false;
  bool _isPulling = false;
  final ValueNotifier<SyncRuntimeStatus> runtimeStatus =
      ValueNotifier(const SyncRuntimeStatus.idle());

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

  Future<void> _processOp(SyncOperation op) async {
    final payload = await _resolvePayload(op);

    switch (op.entityType) {
      case 'task':
        if (op.operation == 'delete') {
          await _taskClient.softDelete(op.entityId);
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
    }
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
  Future<void> pullFromRemote({DateTime? since}) async {
    if (_isPulling) {
      SyncLog.info('pull skipped: already pulling');
      return;
    }
    _isPulling = true;
    final sinceDate =
        since ?? DateTime.now().subtract(const Duration(days: 30));
    SyncLog.info('pull start: since=${sinceDate.toIso8601String()}');
    _setStatus(
      const SyncRuntimeStatus(
        phase: SyncPhase.pulling,
      ),
    );
    var total = 0;
    var completed = 0;
    try {
      // Pull tasks
      final remoteTasks = await _taskClient.fetchSince(sinceDate);
      total += remoteTasks.length;
      _setStatus(
        SyncRuntimeStatus(
          phase: SyncPhase.pulling,
          completed: completed,
          total: total > 0 ? total : null,
        ),
      );
      var insertedTasks = 0;
      var updatedTasks = 0;
      for (final remote in remoteTasks) {
        final local = await _db.taskDao.getById(remote['id'] as String);
        if (local == null) {
          // Remote only: insert locally
          await _db.taskDao.insert(_taskFromRemote(remote));
          insertedTasks += 1;
        } else {
          // Both exist: resolve conflict
          if (_conflictResolver.remoteWins(
            local: {'updated_at': local.updatedAt.toIso8601String()},
            remote: {'updated_at': remote['updated_at'] as String},
          )) {
            await _db.taskDao.updateRow(_taskFromRemote(remote));
            updatedTasks += 1;
          }
        }
        completed += 1;
        _setStatus(
          runtimeStatus.value.copyWith(completed: completed),
        );
      }
      SyncLog.info(
        'pull tasks done: fetched=${remoteTasks.length} inserted=$insertedTasks updated=$updatedTasks',
      );

      // Pull courses
      final remoteCourses = await _courseClient.fetchSince(sinceDate);
      total += remoteCourses.length;
      _setStatus(
        runtimeStatus.value.copyWith(
          total: total > 0 ? total : null,
        ),
      );
      var insertedCourses = 0;
      var updatedCourses = 0;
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
        completed += 1;
        _setStatus(
          runtimeStatus.value.copyWith(completed: completed),
        );
      }
      SyncLog.info(
        'pull courses done: fetched=${remoteCourses.length} inserted=$insertedCourses updated=$updatedCourses',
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

  LocalTasksCompanion _taskFromRemote(Map<String, dynamic> r) {
    return LocalTasksCompanion(
      id: Value(r['id'] as String),
      userId: Value(r['user_id'] as String),
      title: Value(r['title'] as String),
      dueAt: Value(DateTime.parse(r['due_at'] as String)),
      courseId: Value(r['course_id'] as String?),
      courseName: const Value(''),
      isImportant: Value(r['is_important'] as bool? ?? false),
      isCompleted: Value(r['status'] == 'completed'),
      status: Value(r['status'] as String? ?? 'pending'),
      completedAt: Value(r['completed_at'] != null
          ? DateTime.parse(r['completed_at'] as String)
          : null),
      note: Value(r['note'] as String?),
      sourceId: Value(r['source_id'] as String?),
      sharedTaskId: Value(r['shared_task_id'] as String?),
      spaceId: Value(r['space_id'] as String?),
      deletedAt: Value(r['deleted_at'] != null
          ? DateTime.parse(r['deleted_at'] as String)
          : null),
      createdAt: Value(DateTime.parse(r['created_at'] as String)),
      updatedAt: Value(DateTime.parse(r['updated_at'] as String)),
    );
  }

  LocalCoursesCompanion _courseFromRemote(Map<String, dynamic> r) {
    return LocalCoursesCompanion(
      id: Value(r['id'] as String),
      userId: Value(r['user_id'] as String),
      name: Value(r['name'] as String),
      colorHex: Value(r['color'] as String? ?? '#5D5FEF'),
      deletedAt: Value(r['deleted_at'] != null
          ? DateTime.parse(r['deleted_at'] as String)
          : null),
      createdAt: Value(DateTime.parse(r['created_at'] as String)),
      updatedAt: Value(DateTime.parse(r['updated_at'] as String)),
    );
  }
}
