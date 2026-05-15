import 'package:allflow/models/shared_task.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:drift/drift.dart';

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
    updatedBy: Value(t.updatedBy),
    deletedAt: Value(t.deletedAt),
    createdAt: Value(t.createdAt),
    updatedAt: Value(t.updatedAt),
  );
}
