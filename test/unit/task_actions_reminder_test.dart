import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    await container.read(todayTasksProvider.future);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('rescheduling an overdue task preserves its reminder lead times',
      () async {
    final now = DateTime.now();
    final task = Task(
      id: 'overdue-task',
      userId: 'user-1',
      title: '逾期任务',
      dueAt: now.subtract(const Duration(days: 2)),
    );
    await container.read(todayTasksProvider.notifier).addTask(task);
    final originalTask =
        await container.read(taskRepositoryProvider).getById(task.id);

    final reminders = container.read(reminderRepositoryProvider);
    await reminders.replaceForTask(
      task: task,
      leadMinutes: const [0, 30, 1440],
    );
    final rescheduledDueAt = DateTime(
      now.year,
      now.month,
      now.day + 3,
      now.hour,
      now.minute,
      now.second,
    );

    await container
        .read(taskActionsProvider.notifier)
        .rescheduleTask(task, rescheduledDueAt);

    final savedTask =
        await container.read(taskRepositoryProvider).getById(task.id);
    final savedReminders = await reminders.getByTaskId(task.id);
    final savedLeadMinutes = savedReminders
        .map((reminder) =>
            savedTask!.dueAt.difference(reminder.remindAt).inMinutes)
        .toList()
      ..sort();

    expect(savedTask?.dueAt, rescheduledDueAt);
    expect(savedLeadMinutes, [0, 30, 1440]);

    await container
        .read(taskActionsProvider.notifier)
        .rescheduleTask(savedTask!, originalTask!.dueAt);

    final restoredTask =
        await container.read(taskRepositoryProvider).getById(task.id);
    final restoredReminders = await reminders.getByTaskId(task.id);
    final restoredLeadMinutes = restoredReminders
        .map((reminder) =>
            restoredTask!.dueAt.difference(reminder.remindAt).inMinutes)
        .toList()
      ..sort();

    expect(restoredTask?.dueAt, originalTask.dueAt);
    expect(restoredLeadMinutes, [0, 30, 1440]);
  });
}
