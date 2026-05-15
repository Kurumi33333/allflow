import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/local_sources.dart';

part 'source_dao.g.dart';

@DriftAccessor(tables: [LocalSources])
class SourceDao extends DatabaseAccessor<AppDatabase> with _$SourceDaoMixin {
  SourceDao(super.db);

  Future<LocalSource?> getById(String id) =>
      (select(localSources)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insert(LocalSourcesCompanion entry) =>
      into(localSources).insert(entry);
}
