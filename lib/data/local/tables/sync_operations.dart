import 'package:drift/drift.dart';

@TableIndex.sql(
  'CREATE INDEX sync_operations_status_created_idx '
  'ON sync_operations (status, created_at);',
)
@TableIndex.sql(
  'CREATE INDEX sync_operations_entity_operation_status_created_idx '
  'ON sync_operations (entity_type, entity_id, operation, status, created_at);',
)
class SyncOperations extends Table {
  TextColumn get id => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()();
  TextColumn get payloadJson => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'sync_operations';
}
