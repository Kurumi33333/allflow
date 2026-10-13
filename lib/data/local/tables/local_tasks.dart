import 'package:drift/drift.dart';

@TableIndex.sql(
  'CREATE INDEX local_tasks_deleted_due_idx '
  'ON local_tasks (deleted_at, due_at);',
)
@TableIndex.sql(
  'CREATE INDEX local_tasks_completed_due_idx '
  'ON local_tasks (is_completed, due_at);',
)
class LocalTasks extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  DateTimeColumn get dueAt => dateTime()();
  TextColumn get courseId => text().nullable()();
  TextColumn get courseName => text().withDefault(const Constant(''))();
  BoolColumn get isImportant => boolean().withDefault(const Constant(false))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get sourceText => text().nullable()();
  TextColumn get sourceId => text().nullable()();
  TextColumn get sharedTaskId => text().nullable()();
  TextColumn get spaceId => text().nullable()();
  TextColumn get recurrenceRule => text().nullable()();
  TextColumn get recurrenceSourceTaskId => text().nullable()();
  TextColumn get checklistItems => text().withDefault(const Constant('[]'))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'local_tasks';
}
