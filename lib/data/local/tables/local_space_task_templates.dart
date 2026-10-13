import 'package:drift/drift.dart';

@TableIndex.sql(
  'CREATE INDEX local_space_task_templates_space_updated_idx '
  'ON local_space_task_templates (space_id, updated_at);',
)
class LocalSpaceTaskTemplates extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text()();
  TextColumn get createdBy => text()();
  TextColumn get name => text()();
  TextColumn get title => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  BoolColumn get isImportant => boolean().withDefault(const Constant(false))();
  IntColumn get daysFromNow => integer().withDefault(const Constant(1))();
  IntColumn get hour => integer()();
  IntColumn get minute => integer()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'local_space_task_templates';
}
