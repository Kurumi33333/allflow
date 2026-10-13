import 'dart:convert';

import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:drift/drift.dart';

TaskStatus _statusFromString(String s) {
  return TaskStatus.values.firstWhere(
    (e) => e.name == s,
    orElse: () => TaskStatus.pending,
  );
}

Task localTaskToModel(LocalTask row) {
  return Task(
    id: row.id,
    userId: row.userId,
    title: row.title,
    dueAt: row.dueAt,
    courseId: row.courseId,
    courseName: row.courseName,
    isImportant: row.isImportant,
    isCompleted: row.isCompleted,
    status: _statusFromString(row.status),
    completedAt: row.completedAt,
    note: row.note,
    sourceId: row.sourceId,
    sourceText: row.sourceText,
    sharedTaskId: row.sharedTaskId,
    spaceId: row.spaceId,
    recurrenceRule: _recurrenceRuleFromText(row.recurrenceRule),
    recurrenceSourceTaskId: row.recurrenceSourceTaskId,
    checklistItems: taskChecklistItemsFromJson(row.checklistItems),
    deletedAt: row.deletedAt,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

LocalTasksCompanion taskToCompanion(Task t) {
  return LocalTasksCompanion(
    id: Value(t.id),
    userId: Value(t.userId),
    title: Value(t.title),
    dueAt: Value(t.dueAt),
    courseId: Value(t.courseId),
    courseName: Value(t.courseName),
    isImportant: Value(t.isImportant),
    isCompleted: Value(t.isCompleted),
    status: Value(t.status.name),
    completedAt: Value(t.completedAt),
    note: Value(t.note),
    sourceId: Value(t.sourceId),
    sourceText: Value(t.sourceText),
    sharedTaskId: Value(t.sharedTaskId),
    spaceId: Value(t.spaceId),
    recurrenceRule: Value(_recurrenceRuleToText(t.recurrenceRule)),
    recurrenceSourceTaskId: Value(t.recurrenceSourceTaskId),
    checklistItems: Value(taskChecklistItemsToText(t.checklistItems)),
    deletedAt: Value(t.deletedAt),
    createdAt: Value(t.createdAt),
    updatedAt: Value(t.updatedAt),
  );
}

Map<String, dynamic> taskToJson(Task t) {
  return {
    'id': t.id,
    'user_id': t.userId,
    'title': t.title,
    'due_at': t.dueAt.toUtc().toIso8601String(),
    'course_id': t.courseId,
    'is_important': t.isImportant,
    'status': t.status.name,
    'completed_at': t.completedAt?.toUtc().toIso8601String(),
    'note': t.note,
    'source_id': t.sourceId,
    'shared_task_id': t.sharedTaskId,
    'space_id': t.spaceId,
    'recurrence_rule': t.recurrenceRule?.toJson(),
    'recurrence_source_task_id': t.recurrenceSourceTaskId,
    'checklist_items': t.checklistItems.map((item) => item.toJson()).toList(),
    'deleted_at': t.deletedAt?.toUtc().toIso8601String(),
    'created_at': t.createdAt.toUtc().toIso8601String(),
    'updated_at': t.updatedAt.toUtc().toIso8601String(),
  };
}

List<TaskChecklistItem> taskChecklistItemsFromJson(Object? value) {
  dynamic decoded = value;
  if (decoded is String) {
    try {
      decoded = jsonDecode(decoded);
    } on FormatException {
      return const [];
    }
  }
  if (decoded is! List) return const [];

  final items = <TaskChecklistItem>[];
  for (final value in decoded) {
    if (value is! Map) continue;
    final json = Map<String, dynamic>.from(value);
    if (json['id'] is! String || json['title'] is! String) continue;
    if ((json['title'] as String).trim().isEmpty) continue;
    items.add(TaskChecklistItem.fromJson(json));
  }
  return items;
}

String taskChecklistItemsToText(List<TaskChecklistItem> items) {
  return jsonEncode(items.map((item) => item.toJson()).toList());
}

TaskRecurrenceRule? _recurrenceRuleFromText(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  try {
    return TaskRecurrenceRule.fromJson(jsonDecode(value));
  } catch (_) {
    return null;
  }
}

String? _recurrenceRuleToText(TaskRecurrenceRule? rule) {
  if (rule == null) return null;
  return jsonEncode(rule.toJson());
}
