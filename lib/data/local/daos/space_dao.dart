import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/local_spaces.dart';

part 'space_dao.g.dart';

@DriftAccessor(tables: [LocalSpaces])
class SpaceDao extends DatabaseAccessor<AppDatabase> with _$SpaceDaoMixin {
  SpaceDao(super.db);

  Future<List<LocalSpace>> getAll() =>
      (select(localSpaces)..where((t) => t.deletedAt.isNull())).get();

  Stream<List<LocalSpace>> watchAll() =>
      (select(localSpaces)..where((t) => t.deletedAt.isNull())).watch();

  Future<LocalSpace?> getById(String id) =>
      (select(localSpaces)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insert(LocalSpacesCompanion entry) =>
      into(localSpaces).insert(entry);

  Future<bool> updateRow(LocalSpacesCompanion entry) =>
      update(localSpaces).replace(entry);

  Future<int> softDelete(String id) =>
      (update(localSpaces)..where((t) => t.id.equals(id)))
          .write(LocalSpacesCompanion(deletedAt: Value(DateTime.now())));
}
