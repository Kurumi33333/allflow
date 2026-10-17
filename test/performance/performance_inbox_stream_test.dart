import 'dart:async';

import 'package:allflow/core/mappers/task_mapper.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'performance_test_harness.dart';

const _pendingCount = 200;
const _completedCount = 5000;

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final base = DateTime(2026, 6, 3, 9);
    final tasks = [
      for (var i = 0; i < _pendingCount; i++)
        Task(
          id: 'pending-$i',
          userId: 'perf-user',
          title: '待办任务 $i',
          dueAt: base.add(Duration(hours: i)),
          createdAt: base,
          updatedAt: base.add(Duration(minutes: i)),
        ),
      for (var i = 0; i < _completedCount; i++)
        Task(
          id: 'completed-$i',
          userId: 'perf-user',
          title: '已完成任务 $i',
          dueAt: base.subtract(Duration(hours: i)),
          isCompleted: true,
          status: TaskStatus.completed,
          completedAt: base.subtract(Duration(hours: i)),
          createdAt: base.subtract(Duration(days: 1, hours: i)),
          updatedAt: base.subtract(Duration(hours: i)),
        ),
    ];
    await db.taskDao.upsertAll([for (final t in tasks) taskToCompanion(t)]);
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('inbox data stream after a single task update', () async {
    final emissions = <List<Task>>[];
    var emitted = Completer<void>();
    container.listen<AsyncValue<List<Task>>>(todayTasksProvider, (_, next) {
      final tasks = next.valueOrNull;
      if (tasks == null) return;
      emissions.add(tasks);
      if (!emitted.isCompleted) emitted.complete();
    });
    await container.read(todayTasksProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    emissions.clear();
    emitted = Completer<void>();

    final repository = TaskRepository(db);
    final target = (await repository.getById('pending-0'))!;
    // Write straight through the DAO so only the watch-stream cost is timed.
    final result = await measureAsync(
      'inbox stream emit after 1 update '
      '($_pendingCount pending + $_completedCount completed)',
      () async {
        await db.taskDao.updateRow(
          taskToCompanion(
            target.copyWith(
              title: '改名后的任务',
              updatedAt: target.updatedAt.add(const Duration(minutes: 1)),
            ),
          ),
        );
        await emitted.future.timeout(const Duration(seconds: 10));
      },
    );
    // ignore: avoid_print
    print('rows mapped per emission: ${emissions.last.length}');

    expect(result.elapsed, lessThan(PerformanceBudget.dataHardLimit));
    expect(emissions.last.any((t) => t.title == '改名后的任务'), isTrue);
  });
}
