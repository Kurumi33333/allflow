import 'package:allflow/models/task_source.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:drift/drift.dart';

SourceType _sourceTypeFromString(String s) {
  return SourceType.values.firstWhere(
    (e) => e.name == s,
    orElse: () => SourceType.manual,
  );
}

TaskSource localSourceToModel(LocalSource row) {
  return TaskSource(
    id: row.id,
    userId: row.userId,
    sourceType: _sourceTypeFromString(row.sourceType),
    rawText: row.rawText,
    sourceSummary: row.sourceSummary,
    saveRawText: row.saveRawText,
    createdAt: row.createdAt,
  );
}

LocalSourcesCompanion sourceToCompanion(TaskSource s) {
  return LocalSourcesCompanion(
    id: Value(s.id),
    userId: Value(s.userId),
    sourceType: Value(s.sourceType.name),
    rawText: Value(s.rawText),
    sourceSummary: Value(s.sourceSummary),
    saveRawText: Value(s.saveRawText),
    createdAt: Value(s.createdAt),
  );
}
