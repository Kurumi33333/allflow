import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/local_space_task_templates.dart';
import 'package:drift/drift.dart';

part 'space_task_template_dao.g.dart';

@DriftAccessor(tables: [LocalSpaceTaskTemplates])
class SpaceTaskTemplateDao extends DatabaseAccessor<AppDatabase>
    with _$SpaceTaskTemplateDaoMixin {
  SpaceTaskTemplateDao(super.db);

  Stream<List<LocalSpaceTaskTemplate>> watchBySpace(String spaceId) {
    return (select(localSpaceTaskTemplates)
          ..where((t) => t.spaceId.equals(spaceId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.asc(t.name),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
  }

  Future<LocalSpaceTaskTemplate?> getById(String id) {
    return (select(localSpaceTaskTemplates)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<List<LocalSpaceTaskTemplate>> getByIds(Iterable<String> ids) {
    final values = ids.toList(growable: false);
    if (values.isEmpty) return Future.value(const []);
    return (select(localSpaceTaskTemplates)..where((t) => t.id.isIn(values)))
        .get();
  }

  Future<int> insert(LocalSpaceTaskTemplatesCompanion entry) {
    return into(localSpaceTaskTemplates).insertOnConflictUpdate(entry);
  }

  Future<void> upsertAll(List<LocalSpaceTaskTemplatesCompanion> entries) {
    if (entries.isEmpty) return Future.value();
    return batch((batch) {
      batch.insertAllOnConflictUpdate(localSpaceTaskTemplates, entries);
    });
  }

  Future<int> softDelete(String id, DateTime deletedAt) {
    return (update(localSpaceTaskTemplates)..where((t) => t.id.equals(id)))
        .write(LocalSpaceTaskTemplatesCompanion(
      updatedAt: Value(deletedAt),
      deletedAt: Value(deletedAt),
    ));
  }

  Future<int> deleteById(String id) {
    return (delete(localSpaceTaskTemplates)..where((t) => t.id.equals(id)))
        .go();
  }

  Future<void> deleteByIds(Iterable<String> ids) async {
    final values = ids.toList(growable: false);
    if (values.isEmpty) return;
    await (delete(localSpaceTaskTemplates)..where((t) => t.id.isIn(values)))
        .go();
  }
}
