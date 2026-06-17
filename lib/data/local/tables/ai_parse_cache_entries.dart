import 'package:drift/drift.dart';

class AiParseCacheEntries extends Table {
  TextColumn get inputHash => text()();
  TextColumn get sourceText => text()();
  TextColumn get resultJson => text()();
  TextColumn get model => text()();
  IntColumn get parserVersion => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {inputHash};

  @override
  String get tableName => 'ai_parse_cache_entries';
}
