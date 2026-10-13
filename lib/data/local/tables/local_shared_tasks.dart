import 'package:drift/drift.dart';

@TableIndex.sql(
  'CREATE INDEX local_shared_tasks_space_deleted_due_idx '
  'ON local_shared_tasks (space_id, deleted_at, due_at);',
)
class LocalSharedTasks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get spaceId => text()();
  DateTimeColumn get dueAt => dateTime()();
  BoolColumn get isImportant => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();
  TextColumn get sourceText => text().nullable()();
  BoolColumn get sourceVisible => boolean().withDefault(const Constant(true))();
  TextColumn get createdBy => text()();
  TextColumn get assigneeId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('open'))();
  TextColumn get postedBy => text().nullable()();
  TextColumn get updatedBy => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'local_shared_tasks';
}
