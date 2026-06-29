import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/local_tasks.dart';

part 'task_dao.g.dart';

@DriftAccessor(tables: [LocalTasks])
class TaskDao extends DatabaseAccessor<AppDatabase> with _$TaskDaoMixin {
  TaskDao(super.db);

  Future<List<LocalTask>> getAll({int limit = 200}) => (select(localTasks)
        ..where((t) => t.deletedAt.isNull())
        ..limit(limit))
      .get();

  Stream<List<LocalTask>> watchAll({int limit = 200}) => (select(localTasks)
        ..where((t) => t.deletedAt.isNull())
        ..limit(limit))
      .watch();

  Future<LocalTask?> getById(String id) =>
      (select(localTasks)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<LocalTask>> getByIds(Iterable<String> ids) {
    final values = ids.toList(growable: false);
    if (values.isEmpty) return Future.value(const []);
    return (select(localTasks)..where((t) => t.id.isIn(values))).get();
  }

  Future<LocalTask?> getByRecurrenceSourceTaskId(String sourceTaskId) {
    return (select(localTasks)
          ..where((t) => t.deletedAt.isNull())
          ..where((t) => t.recurrenceSourceTaskId.equals(sourceTaskId))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<List<LocalTask>> getByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(localTasks)
          ..where((t) => t.deletedAt.isNull())
          ..where((t) =>
              t.dueAt.isBiggerOrEqualValue(start) &
              t.dueAt.isSmallerThanValue(end)))
        .get();
  }

  Future<List<LocalTask>> getOverdue({int limit = 50}) {
    final now = DateTime.now();
    return (select(localTasks)
          ..where((t) => t.deletedAt.isNull())
          ..where((t) =>
              t.isCompleted.equals(false) & t.dueAt.isSmallerThanValue(now))
          ..limit(limit))
        .get();
  }

  Future<int> insert(LocalTasksCompanion entry) =>
      into(localTasks).insert(entry);

  Future<void> upsertAll(List<LocalTasksCompanion> entries) {
    if (entries.isEmpty) return Future.value();
    return batch((batch) {
      batch.insertAllOnConflictUpdate(localTasks, entries);
    });
  }

  Future<bool> updateRow(LocalTasksCompanion entry) =>
      update(localTasks).replace(entry);

  Future<void> updateCourseNamesByCourseId(
      Map<String, String> namesById) async {
    if (namesById.isEmpty) return;
    await batch((batch) {
      for (final entry in namesById.entries) {
        batch.update(
          localTasks,
          LocalTasksCompanion(courseName: Value(entry.value)),
          where: (t) => t.courseId.equals(entry.key) & t.deletedAt.isNull(),
        );
      }
    });
  }

  Future<int> softDelete(String id) {
    final now = DateTime.now();
    return (update(localTasks)..where((t) => t.id.equals(id))).write(
      LocalTasksCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }
}
