import 'package:drift/drift.dart';

class LocalSharedTaskReceipts extends Table {
  TextColumn get id => text()();
  TextColumn get sharedTaskId => text()();
  TextColumn get userId => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get personalTaskId => text().nullable()();
  DateTimeColumn get pulledAt => dateTime().nullable()();
  DateTimeColumn get ignoredAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {sharedTaskId, userId}
      ];

  @override
  String get tableName => 'local_shared_task_receipts';
}
