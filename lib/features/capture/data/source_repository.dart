import 'package:uuid/uuid.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/models/task_source.dart';
import 'package:allflow/core/mappers/source_mapper.dart';

class SourceRepository {
  SourceRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();

  Future<TaskSource?> getById(String id) async {
    final row = await _db.sourceDao.getById(id);
    return row == null ? null : localSourceToModel(row);
  }

  Future<TaskSource> create(TaskSource source) async {
    final now = DateTime.now();
    final s = TaskSource(
      id: source.id.isEmpty ? _uuid.v4() : source.id,
      userId: source.userId,
      sourceType: source.sourceType,
      rawText: source.rawText,
      sourceSummary: source.sourceSummary,
      saveRawText: source.saveRawText,
      createdAt: now,
    );
    await _db.sourceDao.insert(sourceToCompanion(s));
    return s;
  }
}
