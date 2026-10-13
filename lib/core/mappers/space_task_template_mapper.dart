import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/models/space_task_template.dart';
import 'package:drift/drift.dart';

SpaceTaskTemplate spaceTaskTemplateFromLocal(LocalSpaceTaskTemplate row) {
  return SpaceTaskTemplate(
    id: row.id,
    name: row.name,
    title: row.title,
    note: row.note,
    isImportant: row.isImportant,
    daysFromNow: row.daysFromNow,
    hour: row.hour,
    minute: row.minute,
    spaceId: row.spaceId,
    createdBy: row.createdBy,
  );
}

LocalSpaceTaskTemplatesCompanion spaceTaskTemplateToCompanion({
  required SpaceTaskTemplate template,
  required DateTime createdAt,
  required DateTime updatedAt,
  DateTime? deletedAt,
}) {
  return LocalSpaceTaskTemplatesCompanion.insert(
    id: template.id,
    spaceId: template.spaceId!,
    createdBy: template.createdBy!,
    name: template.name,
    title: template.title,
    note: Value(template.note),
    isImportant: Value(template.isImportant),
    daysFromNow: Value(template.daysFromNow),
    hour: template.hour,
    minute: template.minute,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: Value(deletedAt),
  );
}

Map<String, dynamic> spaceTaskTemplateToRemoteJson({
  required SpaceTaskTemplate template,
  required DateTime createdAt,
  required DateTime updatedAt,
  DateTime? deletedAt,
}) {
  return {
    ...template.toJson(),
    'space_id': template.spaceId,
    'created_by': template.createdBy,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };
}

LocalSpaceTaskTemplatesCompanion spaceTaskTemplateFromRemote(
  Map<String, dynamic> row,
) {
  final now = DateTime.now();
  return spaceTaskTemplateToCompanion(
    template: SpaceTaskTemplate.fromJson(row),
    createdAt: _remoteDate(row['created_at']) ?? now,
    updatedAt: _remoteDate(row['updated_at']) ?? now,
    deletedAt: _remoteDate(row['deleted_at']),
  );
}

DateTime? _remoteDate(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.parse(value).toLocal();
}
