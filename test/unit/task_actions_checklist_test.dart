import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTodayTasksNotifier extends TodayTasksNotifier {
  _FakeTodayTasksNotifier(this._tasks);

  List<Task> _tasks;
  var updateCount = 0;

  @override
  Future<List<Task>> build() async => _tasks;

  @override
  Future<Task> updateTask(Task task) async {
    updateCount++;
    _tasks = [
      for (final current in _tasks)
        if (current.id == task.id) task else current,
    ];
    state = AsyncValue.data(_tasks);
    return task;
  }
}

void main() {
  test('toggling a checklist item persists against the latest task snapshot',
      () async {
    final task = Task(
      id: 'task-1',
      userId: 'user-1',
      title: '准备报告',
      dueAt: DateTime(2026, 10, 13),
      checklistItems: const [
        TaskChecklistItem(id: 'outline', title: '写出提纲'),
        TaskChecklistItem(id: 'review', title: '检查资料'),
      ],
    );
    final fakeTasksNotifier = _FakeTodayTasksNotifier([task]);
    final container = ProviderContainer(
      overrides: [
        todayTasksProvider.overrideWith(() => fakeTasksNotifier),
      ],
    );
    addTearDown(container.dispose);

    await container.read(todayTasksProvider.future);
    final actions = container.read(taskActionsProvider.notifier);

    await actions.toggleChecklistItem(task: task, itemId: 'outline');
    final firstUpdatedTask = container.read(todayTasksProvider).requireValue[0];
    expect(firstUpdatedTask.checklistItems.first.isCompleted, isTrue);

    await actions.toggleChecklistItem(task: task, itemId: 'review');
    final secondUpdatedTask =
        container.read(todayTasksProvider).requireValue[0];
    expect(secondUpdatedTask.checklistItems[0].isCompleted, isTrue);
    expect(secondUpdatedTask.checklistItems[1].isCompleted, isTrue);
    expect(fakeTasksNotifier.updateCount, 2);
  });

  test('unknown checklist item ids do not update a task', () async {
    final task = Task(
      id: 'task-1',
      userId: 'user-1',
      title: '准备报告',
      dueAt: DateTime(2026, 10, 13),
      checklistItems: const [
        TaskChecklistItem(id: 'outline', title: '写出提纲'),
      ],
    );
    final fakeTasksNotifier = _FakeTodayTasksNotifier([task]);
    final container = ProviderContainer(
      overrides: [
        todayTasksProvider.overrideWith(() => fakeTasksNotifier),
      ],
    );
    addTearDown(container.dispose);

    await container.read(todayTasksProvider.future);
    await container.read(taskActionsProvider.notifier).toggleChecklistItem(
          task: task,
          itemId: 'missing',
        );

    expect(fakeTasksNotifier.updateCount, 0);
    expect(
      container
          .read(todayTasksProvider)
          .requireValue
          .single
          .checklistItems
          .single
          .isCompleted,
      isFalse,
    );
  });
}
