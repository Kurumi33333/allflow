import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/sync/sync_queue.dart';
import 'package:allflow/data/sync/conflict_resolver.dart';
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

  bool _isSyncing = false;

  /// Process all pending sync operations.
  Future<void> push() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final ops = await _queue.getPendingOps();
      for (final op in ops) {
        try {
          await _processOp(op);
          await _queue.markSuccess(op.id);
        } catch (e) {
          if (op.retryCount < 5) {
            await _queue.markFailed(op.id, e.toString());
          } else {
            await _queue.markSuccess(op.id); // drop after max retries
          }
        }
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _processOp(SyncOperation op) async {
    final payload = jsonDecode(op.payloadJson) as Map<String, dynamic>;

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

  /// Pull remote changes into local DB.
  /// Called on login, pull-to-refresh, or after network recovery.
  Future<void> pullFromRemote({DateTime? since}) async {
    final sinceDate =
        since ?? DateTime.now().subtract(const Duration(days: 30));

    // Pull tasks
    final remoteTasks = await _taskClient.fetchSince(sinceDate);
    for (final remote in remoteTasks) {
      final local = await _db.taskDao.getById(remote['id'] as String);
      if (local == null) {
        // Remote only: insert locally
        await _db.taskDao.insert(_taskFromRemote(remote));
      } else {
        // Both exist: resolve conflict
        if (_conflictResolver.remoteWins(
          local: {'updated_at': local.updatedAt.toIso8601String()},
          remote: {'updated_at': remote['updated_at'] as String},
        )) {
          await _db.taskDao.updateRow(_taskFromRemote(remote));
        }
      }
    }

    // Pull courses
    final remoteCourses = await _courseClient.fetchSince(sinceDate);
    for (final remote in remoteCourses) {
      final local = await _db.courseDao.getById(remote['id'] as String);
      if (local == null) {
        await _db.courseDao.insert(_courseFromRemote(remote));
      } else if (_conflictResolver.remoteWins(
        local: {'updated_at': local.updatedAt.toIso8601String()},
        remote: {'updated_at': remote['updated_at'] as String},
      )) {
        await _db.courseDao.updateRow(_courseFromRemote(remote));
      }
    }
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
