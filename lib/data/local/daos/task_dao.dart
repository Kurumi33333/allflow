import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/local_tasks.dart';
import 'package:allflow/models/space_task_stats.dart';
import 'package:allflow/models/task.dart';

part 'task_dao.g.dart';

@DriftAccessor(tables: [LocalTasks])
class TaskDao extends DatabaseAccessor<AppDatabase> with _$TaskDaoMixin {
  TaskDao(super.db);

  Future<List<LocalTask>> getAll() =>
      (select(localTasks)..where((t) => t.deletedAt.isNull())).get();

  Future<List<LocalTask>> getIncomplete() => (select(localTasks)
        ..where((t) => t.deletedAt.isNull() & t.isCompleted.equals(false)))
      .get();

  Stream<List<LocalTask>> watchAll() =>
      (select(localTasks)..where((t) => t.deletedAt.isNull())).watch();

  Stream<Map<String, SpaceTaskStats>> watchSpaceTaskStats() {
    return customSelect(
      'SELECT space_id, '
      'SUM(CASE WHEN is_completed = 0 THEN 1 ELSE 0 END) AS pending_count, '
      'SUM(CASE WHEN is_completed = 1 THEN 1 ELSE 0 END) AS completed_count '
      'FROM local_tasks '
      "WHERE deleted_at IS NULL AND space_id IS NOT NULL AND space_id <> '' "
      'GROUP BY space_id',
      readsFrom: {localTasks},
    ).watch().map(
          (rows) => {
            for (final row in rows)
              row.read<String>('space_id'): SpaceTaskStats(
                pendingCount: row.read<int>('pending_count'),
                completedCount: row.read<int>('completed_count'),
              ),
          },
        );
  }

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

  Future<int> updatePendingIfUnchanged({
    required String id,
    required DateTime expectedUpdatedAt,
    required LocalTasksCompanion changes,
    String? recurrenceSourceTaskId,
  }) {
    return (update(localTasks)
          ..where(
            (t) =>
                t.id.equals(id) &
                t.updatedAt.equals(expectedUpdatedAt) &
                t.isCompleted.equals(false) &
                t.status.isNotValue('completed') &
                t.deletedAt.isNull() &
                (recurrenceSourceTaskId == null
                    ? const Constant(true)
                    : t.recurrenceSourceTaskId.equals(recurrenceSourceTaskId)),
          ))
        .write(changes);
  }

  Future<int> restoreCompletionIfUnchanged({
    required String id,
    required DateTime expectedUpdatedAt,
    required TaskStatus restoredStatus,
    required DateTime? completedAt,
    required DateTime updatedAt,
  }) {
    return (update(localTasks)
          ..where(
            (t) =>
                t.id.equals(id) &
                t.updatedAt.equals(expectedUpdatedAt) &
                t.isCompleted.equals(true) &
                t.status.equals('completed') &
                t.deletedAt.isNull(),
          ))
        .write(
      LocalTasksCompanion(
        isCompleted: const Value(false),
        status: Value(restoredStatus.name),
        completedAt: Value(completedAt),
        updatedAt: Value(updatedAt),
      ),
    );
  }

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
