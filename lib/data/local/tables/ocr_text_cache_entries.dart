import 'package:drift/drift.dart';

class OcrTextCacheEntries extends Table {
  TextColumn get imageHash => text()();
  TextColumn get recognizedText => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {imageHash};

  @override
  String get tableName => 'ocr_text_cache_entries';
}
