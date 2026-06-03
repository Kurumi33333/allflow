import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'performance_test_harness.dart';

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

  test('creates 200 local tasks and sync ops within data budget', () async {
    final tasks = buildPerformanceTasks(200);

    final result = await measureAsync(
      'repository create 200 tasks',
      () async {
        for (final task in tasks) {
          await repository.create(task);
        }
      },
    );

    expect(result.elapsed, lessThan(PerformanceBudget.dataHardLimit));
  });

  test('reads 200 local tasks within data budget', () async {
    for (final task in buildPerformanceTasks(200)) {
      await repository.create(task);
    }

    final result = await measureAsync(
      'repository read 200 tasks',
      () async {
        final tasks = await repository.getAll();
        expect(tasks, hasLength(200));
      },
    );

    expect(result.elapsed, lessThan(PerformanceBudget.dataHardLimit));
  });

  test('merges repeated updates into one pending sync op within data budget',
      () async {
    final created = await repository.create(
      Task(
        id: '',
        userId: 'perf-user',
        title: '性能同步任务',
        dueAt: DateTime(2026, 6, 3, 9),
      ),
    );

    final result = await measureAsync(
      'repository merge 100 updates',
      () async {
        for (var index = 0; index < 100; index++) {
          await repository.update(created.copyWith(title: '性能同步任务 $index'));
        }
      },
    );

    final ops = await db.syncOperationDao.getPending();
    expect(ops, hasLength(1));
    expect(result.elapsed, lessThan(PerformanceBudget.dataHardLimit));
  });
}
