import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_time_logic.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

import 'performance_test_harness.dart';

void main() {
  group('performance baselines', () {
    test('partitions 1000 inbox tasks within the sync budget', () {
      final tasks = buildPerformanceTasks(1000);

      final result = measureSync(
        'partition inbox 1000 tasks',
        () => partitionInboxTasks(tasks, DateTime(2026, 6, 3, 9)),
      );

      expect(result.elapsed, lessThan(PerformanceBudget.syncHardLimit));
    });

    test('sorts 1000 completed tasks within the sync budget', () {
      final tasks = buildPerformanceTasks(
        1000,
        status: TaskStatus.completed,
      );

      final result = measureSync(
        'sort completed 1000 tasks',
        () => sortCompletedTasksByLatestAction([...tasks]),
      );

      expect(result.elapsed, lessThan(PerformanceBudget.syncHardLimit));
    });

    test('filters 1000 tasks for search within the sync budget', () {
      final tasks = buildPerformanceTasks(1000);

      final result = measureSync(
        'search filter 1000 tasks',
        () {
          final matches = tasks.where((task) {
            return task.title.contains('999') ||
                (task.note?.contains('999') ?? false) ||
                (task.sourceText?.contains('999') ?? false);
          }).toList();
          expect(matches, isNotEmpty);
        },
      );

      expect(result.elapsed, lessThan(PerformanceBudget.syncHardLimit));
    });

    test('counts 1000 calendar tasks by day within the sync budget', () {
      final tasks = buildPerformanceTasks(1000);

      final result = measureSync(
        'calendar count 1000 tasks',
        () {
          final counts = <DateTime, int>{};
          for (final task in tasks) {
            final day = DateTime(
              task.dueAt.year,
              task.dueAt.month,
              task.dueAt.day,
            );
            counts.update(day, (value) => value + 1, ifAbsent: () => 1);
          }
          expect(counts, isNotEmpty);
        },
      );

      expect(result.elapsed, lessThan(PerformanceBudget.syncHardLimit));
    });
  });
}
