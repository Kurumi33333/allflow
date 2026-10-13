import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late TaskRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = TaskRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('getAll and watchAll include every active task beyond 200 rows',
      () async {
    final createdAt = DateTime(2026, 10, 1, 9);
    await db.taskDao.upsertAll([
      for (var index = 0; index < 205; index++)
        LocalTasksCompanion.insert(
          id: 'task-$index',
          userId: 'user-1',
          title: '任务 $index',
          dueAt: createdAt.add(Duration(minutes: index)),
          createdAt: createdAt,
          updatedAt: createdAt,
        ),
    ]);
    await db.taskDao.softDelete('task-204');

    final loaded = await repository.getAll();
    final watched = await repository.watchAll().first;

    expect(loaded, hasLength(204));
    expect(watched, hasLength(204));
    expect(loaded.map((task) => task.id), contains('task-203'));
    expect(watched.map((task) => task.id), contains('task-203'));
    expect(loaded.map((task) => task.id), isNot(contains('task-204')));
    expect(watched.map((task) => task.id), isNot(contains('task-204')));
  });
}
