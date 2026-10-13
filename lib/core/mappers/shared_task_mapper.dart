import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/shared_task_update_event.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:drift/drift.dart';
import 'dart:convert';

SharedTask localSharedTaskToModel(LocalSharedTask row) {
  return SharedTask(
    id: row.id,
    title: row.title,
    spaceId: row.spaceId,
    dueAt: row.dueAt,
    isImportant: row.isImportant,
    note: row.note,
    sourceText: row.sourceText,
    sourceVisible: row.sourceVisible,
    createdBy: row.createdBy,
    assigneeId: row.assigneeId,
    status: SharedTaskStatus.fromValue(row.status),
    postedBy: row.postedBy ?? '',
    updatedBy: row.updatedBy,
    deletedAt: row.deletedAt,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

LocalSharedTasksCompanion sharedTaskToCompanion(SharedTask t) {
  return LocalSharedTasksCompanion(
    id: Value(t.id),
    title: Value(t.title),
    spaceId: Value(t.spaceId),
    dueAt: Value(t.dueAt),
    isImportant: Value(t.isImportant),
    note: Value(t.note),
    sourceText: Value(t.sourceText),
    sourceVisible: Value(t.sourceVisible),
    createdBy: Value(t.createdBy),
    assigneeId: Value(t.assigneeId),
    status: Value(t.status.value),
    postedBy: Value(t.postedBy.trim().isEmpty ? null : t.postedBy.trim()),
    updatedBy: Value(t.updatedBy),
    deletedAt: Value(t.deletedAt),
    createdAt: Value(t.createdAt),
    updatedAt: Value(t.updatedAt),
  );
}

Map<String, dynamic> sharedTaskToJson(SharedTask t) {
  return {
    'id': t.id,
    'space_id': t.spaceId,
    'title': t.title,
    'due_at': t.dueAt.toUtc().toIso8601String(),
    'is_important': t.isImportant,
    'note': t.note,
    'source_text': t.sourceText,
    'source_visible': t.sourceVisible,
    'created_by': t.createdBy,
    'assignee_id': t.assigneeId,
    'status': t.status.value,
    'created_by_display_name':
        t.postedBy.trim().isEmpty ? null : t.postedBy.trim(),
    'updated_by': t.updatedBy,
    'deleted_at': t.deletedAt?.toUtc().toIso8601String(),
    'created_at': t.createdAt.toUtc().toIso8601String(),
    'updated_at': t.updatedAt.toUtc().toIso8601String(),
  };
}

LocalSharedTasksCompanion sharedTaskFromRemote(Map<String, dynamic> r) {
  return LocalSharedTasksCompanion(
    id: Value(r['id'] as String),
    title: Value(r['title'] as String),
    spaceId: Value(r['space_id'] as String),
    dueAt: Value(_parseDate(r['due_at']) ?? DateTime.now()),
    isImportant: Value(r['is_important'] as bool? ?? false),
    note: Value(r['note'] as String?),
    sourceText: Value(r['source_text'] as String?),
    sourceVisible: Value(r['source_visible'] as bool? ?? true),
    createdBy: Value(r['created_by'] as String),
    assigneeId: Value(r['assignee_id'] as String?),
    status: Value(r['status'] as String? ?? SharedTaskStatus.open.value),
    postedBy: Value(r['created_by_display_name'] as String?),
    updatedBy: Value(r['updated_by'] as String?),
    deletedAt: Value(_parseDate(r['deleted_at'])),
    createdAt: Value(_parseDate(r['created_at']) ?? DateTime.now()),
    updatedAt: Value(_parseDate(r['updated_at']) ?? DateTime.now()),
  );
}

Map<String, dynamic> sharedTaskReceiptToJson(LocalSharedTaskReceipt receipt) {
  return {
    'id': receipt.id,
    'shared_task_id': receipt.sharedTaskId,
    'user_id': receipt.userId,
    'status': receipt.status,
    'personal_task_id': receipt.personalTaskId,
    'pulled_at': receipt.pulledAt?.toUtc().toIso8601String(),
    'ignored_at': receipt.ignoredAt?.toUtc().toIso8601String(),
  };
}

LocalSharedTaskReceiptsCompanion sharedTaskReceiptFromRemote(
  Map<String, dynamic> r,
) {
  return LocalSharedTaskReceiptsCompanion.insert(
    id: r['id'] as String,
    sharedTaskId: r['shared_task_id'] as String,
    userId: r['user_id'] as String,
    status: Value(r['status'] as String? ?? 'pending'),
    personalTaskId: Value(r['personal_task_id'] as String?),
    pulledAt: Value(_parseDate(r['pulled_at'])),
    ignoredAt: Value(_parseDate(r['ignored_at'])),
  );
}

LocalSharedTaskUpdateEventsCompanion sharedTaskUpdateEventFromRemote(
  Map<String, dynamic> r,
) {
  return LocalSharedTaskUpdateEventsCompanion.insert(
    id: r['id'] as String,
    sharedTaskId: r['shared_task_id'] as String,
    updatedBy: r['updated_by'] as String,
    changedFieldsJson: jsonEncode(r['changed_fields'] ?? <String, dynamic>{}),
    oldSnapshotJson: Value(
      r['old_snapshot'] == null ? null : jsonEncode(r['old_snapshot']),
    ),
    newSnapshotJson: Value(
      r['new_snapshot'] == null ? null : jsonEncode(r['new_snapshot']),
    ),
    createdAt: _parseDate(r['created_at']) ?? DateTime.now(),
  );
}

SharedTaskUpdateEvent localSharedTaskUpdateEventToModel(
  LocalSharedTaskUpdateEvent row,
) {
  return SharedTaskUpdateEvent(
    id: row.id,
    sharedTaskId: row.sharedTaskId,
    updatedBy: row.updatedBy,
    changedFields: _decodeChangedFields(row.changedFieldsJson),
    createdAt: row.createdAt,
  );
}

LocalSharedTaskUpdateEventsCompanion sharedTaskUpdateEventToCompanion(
  SharedTaskUpdateEvent event,
) {
  return LocalSharedTaskUpdateEventsCompanion.insert(
    id: event.id,
    sharedTaskId: event.sharedTaskId,
    updatedBy: event.updatedBy,
    changedFieldsJson: jsonEncode(event.changedFields),
    createdAt: event.createdAt,
  );
}

Map<String, dynamic> sharedTaskUpdateEventToJson(
  SharedTaskUpdateEvent event,
) {
  return {
    'id': event.id,
    'shared_task_id': event.sharedTaskId,
    'updated_by': event.updatedBy,
    'changed_fields': event.changedFields,
    'created_at': event.createdAt.toUtc().toIso8601String(),
  };
}

List<String> _decodeChangedFields(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is List) {
    return decoded.whereType<String>().toList(growable: false);
  }
  if (decoded is Map) {
    return decoded.keys.map((key) => key.toString()).toList(growable: false);
  }
  return const [];
}

DateTime? _parseDate(Object? value) {
  if (value == null) return null;
  return DateTime.parse(value as String).toLocal();
}
