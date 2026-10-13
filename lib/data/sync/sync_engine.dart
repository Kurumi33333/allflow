import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:allflow/core/mappers/task_mapper.dart';
import 'package:allflow/core/mappers/space_mapper.dart';
import 'package:allflow/core/mappers/shared_task_mapper.dart';
import 'package:allflow/core/mappers/space_task_template_mapper.dart';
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
import 'package:allflow/data/remote/supabase_space_task_template_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

part '_sync_pull.dart';
part '_sync_repair.dart';

class SyncEngine {
  SyncEngine({
    required AppDatabase db,
    SupabaseClient? supabase,
    SupabaseTaskCrudClient? taskClient,
    SupabaseCourseClient? courseClient,
    SupabaseSharedTaskClient? sharedTaskClient,
    SupabaseSpaceClient? spaceClient,
    SupabaseSpaceTaskTemplateClient? spaceTaskTemplateClient,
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
        _spaceTaskTemplateClient = spaceTaskTemplateClient ??
            SupabaseSpaceTaskTemplateClient(supabase),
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
  final SupabaseSpaceTaskTemplateClient _spaceTaskTemplateClient;
  final SyncCursorStore _cursorStore;
  final String? Function() _currentUserIdProvider;

  static const _maxRetries = 5;
  static const _epoch = 0;

  bool _isSyncing = false;
  bool _isPulling = false;
  final ValueNotifier<SyncRuntimeStatus> runtimeStatus =
      ValueNotifier(const SyncRuntimeStatus.idle());

  Future<void> pushIfNeeded() => _pushPending(skipEmpty: true);

  Future<void> push() => _pushPending(skipEmpty: false);

  Future<void> _pushPending({required bool skipEmpty}) async {
    if (_isSyncing) {
      SyncLog.info('push skipped: already syncing');
      return;
    }
    _isSyncing = true;
    try {
      final ops = await _queue.getPendingOps();
      if (ops.isEmpty && skipEmpty) {
        SyncLog.info('push skipped: queue empty');
        return;
      }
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
      case 'space_task_template':
        if (op.operation == 'delete') {
          await _spaceTaskTemplateClient.softDelete(
            op.entityId,
            deletedAt:
                _parseRemoteDate(payload['deleted_at']) ?? DateTime.now(),
          );
        } else {
          await _spaceTaskTemplateClient.upsert(payload);
        }
        break;
      case 'space_member_preference':
        await _spaceClient.updateMemberPreferences(payload);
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
      case 'shared_task_update_event':
        await _sharedTaskClient.upsertUpdateEvent(payload);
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

  DateTime? _parseRemoteDate(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return null;
    return DateTime.parse(raw).toLocal();
  }

  void _setStatus(SyncRuntimeStatus status) {
    if (runtimeStatus.value == status) return;
    runtimeStatus.value = status;
  }

  void dispose() {
    runtimeStatus.dispose();
  }
}
