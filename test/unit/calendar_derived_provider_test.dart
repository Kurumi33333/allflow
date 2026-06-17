import 'package:allflow/features/calendar/presentation/providers/calendar_tasks_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTodayTasksNotifier extends TodayTasksNotifier {
  _FakeTodayTasksNotifier(this._tasks);

  final List<Task> _tasks;

  @override
  Future<List<Task>> build() async => _tasks;
}

void main() {
  test('calendar derived providers reuse task data by day', () async {
    final tasks = [
      Task(
        id: 'task-1',
        userId: 'user-1',
        title: '今天任务',
        dueAt: DateTime(2026, 6, 17, 9),
      ),
      Task(
        id: 'task-2',
        userId: 'user-1',
        title: '明天任务',
        dueAt: DateTime(2026, 6, 18, 9),
      ),
      Task(
        id: 'task-3',
        userId: 'user-1',
        title: '今天下午任务',
        dueAt: DateTime(2026, 6, 17, 15),
      ),
    ];
    final container = ProviderContainer(
      overrides: [
        todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier(tasks)),
      ],
    );
    addTearDown(container.dispose);

    await container.read(todayTasksProvider.future);

    final counts = container.read(calendarTaskCountsProvider);
    final selected = container.read(
      selectedDateTasksProvider(DateTime(2026, 6, 17, 20)),
    );

    expect(counts[DateTime(2026, 6, 17)], 2);
    expect(counts[DateTime(2026, 6, 18)], 1);
    expect(selected.map((task) => task.id), ['task-1', 'task-3']);
  });
}
