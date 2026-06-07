import 'package:drift/drift.dart';

class LocalSharedTaskUpdateEvents extends Table {
  TextColumn get id => text()();
  TextColumn get sharedTaskId => text()();
  TextColumn get updatedBy => text()();
  TextColumn get changedFieldsJson => text()();
  TextColumn get oldSnapshotJson => text().nullable()();
  TextColumn get newSnapshotJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'local_shared_task_update_events';
}
