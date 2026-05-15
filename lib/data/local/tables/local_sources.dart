import 'package:drift/drift.dart';

class LocalSources extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get sourceType => text()();
  TextColumn get rawText => text().nullable()();
  TextColumn get sourceSummary => text().nullable()();
  BoolColumn get saveRawText => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'local_sources';
}
