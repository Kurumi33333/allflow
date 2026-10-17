import 'package:allflow/core/mappers/task_mapper.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/utils/task_search.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  final base = DateTime(2026, 6, 10, 9);

  Task task(
    String id, {
    String title = 'task',
    DateTime? dueAt,
    DateTime? completedAt,
    bool completed = false,
    String? note,
    DateTime? createdAt,
  }) {
    return Task(
      id: id,
      userId: 'u',
      title: title,
      dueAt: dueAt ?? base,
      isCompleted: completed,
      status: completed ? TaskStatus.completed : TaskStatus.pending,
      completedAt: completedAt,
      note: note,
      createdAt: createdAt ?? base,
      updatedAt: base,
    );
  }

  Future<void> seed(List<Task> tasks) =>
      db.taskDao.upsertAll([for (final t in tasks) taskToCompanion(t)]);

  Future<List<String>> inboxIds({int? limit, String query = ''}) async {
    final rows = await db.taskDao
        .watchInboxTasks(completedLimit: limit, searchQuery: query)
        .first;
    return [for (final row in rows) row.id];
  }

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('inbox query keeps every pending task and only the newest completed',
      () async {
    await seed([
      task('p1'),
      task('p2'),
      for (var i = 0; i < 6; i++)
        task(
          'c$i',
          completed: true,
          completedAt: base.add(Duration(hours: i)),
        ),
      task('deleted', completed: true, completedAt: base),
    ]);
    await db.taskDao.softDelete('deleted');

    expect(await inboxIds(limit: 3), ['p1', 'p2', 'c5', 'c4', 'c3']);
    expect(await inboxIds(limit: 0), ['p1', 'p2']);
    expect(await inboxIds(), hasLength(8));
    expect(await db.taskDao.watchCompletedCount().first, 6);
  });

  test('completed ranking falls back to updatedAt like the inbox sort',
      () async {
    await seed([
      task('old', completed: true, completedAt: base),
      task('no-completed-at', completed: true).copyWith(
        updatedAt: base.add(const Duration(days: 1)),
      ),
    ]);

    expect(await inboxIds(limit: 1), ['no-completed-at']);
  });

  test('inbox search matches completed tasks the same way as searchTasks',
      () async {
    final tasks = [
      task('pending-miss', title: 'unrelated'),
      task('c-title', title: 'Write Report', completed: true),
      task('c-subsequence', title: 'w r i t e', completed: true),
      task('c-note', title: 'x', note: '100% done_ok', completed: true),
      task('c-miss', title: 'groceries', completed: true),
    ];
    await seed(tasks);

    for (final query in [
      'report',
      'WRT',
      ' wr ite ',
      '100%',
      '%',
      '_ok',
      'z'
    ]) {
      final expected = searchTasks(
        tasks.where((t) => t.isCompleted).toList(),
        query,
      ).map((t) => t.id).toSet();
      final actual = (await inboxIds(query: query))
          .where((id) => id != 'pending-miss')
          .toSet();
      expect(actual, expected, reason: 'query "$query"');
    }
  });

  test('activity query returns tasks completed or created in the range',
      () async {
    final day = DateTime(2026, 6, 10);
    final next = DateTime(2026, 6, 11);
    final old = DateTime(2026, 1, 1);
    await seed([
      task('created-in', createdAt: day),
      task('created-out', createdAt: next.add(const Duration(hours: 1))),
      task('done-in',
          completed: true,
          completedAt: day.add(const Duration(hours: 5)),
          createdAt: old),
      task('done-out',
          completed: true,
          completedAt: next.add(const Duration(hours: 5)),
          createdAt: old),
    ]);

    final ids = {
      for (final row in await db.taskDao.watchActivityBetween(day, next).first)
        row.id,
    };
    expect(ids, {'created-in', 'done-in'});
  });

  test('calendar query returns pending tasks, the range and search hits',
      () async {
    await seed([
      task('pending-far', dueAt: DateTime(2027, 1, 1)),
      task('done-in-range',
          completed: true, dueAt: DateTime(2026, 6, 10), title: 'a'),
      task('done-far',
          completed: true, dueAt: DateTime(2025, 1, 1), title: 'b'),
      task('done-far-hit',
          completed: true, dueAt: DateTime(2025, 1, 1), title: 'budget'),
    ]);
    final from = DateTime(2026, 6, 1);
    final to = DateTime(2026, 7, 1);

    Future<Set<String>> ids([String query = '']) async => {
          for (final row in await db.taskDao
              .watchCalendarTasks(from, to, searchQuery: query)
              .first)
            row.id,
        };

    expect(await ids(), {'pending-far', 'done-in-range'});
    expect(
      await ids('bdg'),
      {'pending-far', 'done-in-range', 'done-far-hit'},
    );
  });

  test('inbox query emits again when a task changes', () async {
    await seed([task('p1')]);
    final emissions = db.taskDao.watchInboxTasks(completedLimit: 5).map(
          (rows) => rows.length,
        );
    final future = emissions.take(2).toList();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await db.taskDao.insert(taskToCompanion(task('p2')));

    expect(await future, [1, 2]);
  });

  test('deleted rows are never returned', () async {
    await seed([task('gone', completed: true, completedAt: base)]);
    await db.taskDao.updateRow(
      taskToCompanion(task('gone', completed: true, completedAt: base))
          .copyWith(deletedAt: Value(base)),
    );

    expect(await inboxIds(), isEmpty);
    expect(await db.taskDao.watchCompletedCount().first, 0);
  });
}
