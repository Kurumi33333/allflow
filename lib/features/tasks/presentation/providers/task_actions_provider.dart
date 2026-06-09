import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/services/notifications/notification_scheduler.dart';

final taskActionsProvider =
    NotifierProvider<TaskActionsNotifier, void>(TaskActionsNotifier.new);

class TaskActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<Task> createTask(
    Task task, {
    Iterable<int> reminderLeadMinutes = const [],
  }) async {
    final created = await ref.read(todayTasksProvider.notifier).addTask(task);
    final effectiveLeadMinutes = await _replaceTaskReminders(
      created,
      reminderLeadMinutes,
    );
    await NotificationScheduler.instance.rebuildForTask(
      created,
      leadMinutes: effectiveLeadMinutes,
    );
    return created;
  }

  Future<void> setComplete(Task task, bool isCompleted) async {
    final updatedTask = task.copyWith(
      isCompleted: isCompleted,
      status: isCompleted ? TaskStatus.completed : TaskStatus.pending,
      completedAt: isCompleted ? DateTime.now() : null,
    );
    await ref.read(todayTasksProvider.notifier).updateTask(updatedTask);
    final leadMinutes = await _storedTaskReminderLeadMinutes(updatedTask);
    await _cancelReminderNotifications(updatedTask.id);
    await NotificationScheduler.instance.rebuildForTask(
      updatedTask,
      leadMinutes: leadMinutes,
    );
  }

  Future<void> toggleComplete(Task task) async {
    await setComplete(task, !task.isCompleted);
  }

  Future<void> deleteTask(String id) async {
    await ref.read(todayTasksProvider.notifier).removeTask(id);
    await _cancelReminderNotifications(id);
    await ref.read(reminderRepositoryProvider).deleteByTaskId(id);
    await NotificationScheduler.instance.cancelForTask(id);
  }

  Future<void> updateTask(
    Task task, {
    Iterable<int>? reminderLeadMinutes,
  }) async {
    await ref.read(todayTasksProvider.notifier).updateTask(task);
    final effectiveLeadMinutes = reminderLeadMinutes == null
        ? await _storedTaskReminderLeadMinutes(task)
        : await _replaceTaskReminders(task, reminderLeadMinutes);
    await NotificationScheduler.instance.rebuildForTask(
      task,
      leadMinutes: effectiveLeadMinutes,
    );
  }

  Future<void> toggleImportant(Task task) async {
    final updatedTask = task.copyWith(isImportant: !task.isImportant);
    await ref.read(todayTasksProvider.notifier).updateTask(updatedTask);
    final leadMinutes = await _storedTaskReminderLeadMinutes(updatedTask);
    await NotificationScheduler.instance.rebuildForTask(
      updatedTask,
      leadMinutes: leadMinutes,
    );
  }

  Future<List<int>> _replaceTaskReminders(
    Task task,
    Iterable<int> leadMinutes,
  ) async {
    final effectiveLeadMinutes = schedulableTaskReminderLeadMinutes(
      dueAt: task.dueAt,
      now: DateTime.now(),
      leadMinutes: leadMinutes,
    );
    await _cancelReminderNotifications(task.id);
    await ref.read(reminderRepositoryProvider).replaceForTask(
          task: task,
          leadMinutes: effectiveLeadMinutes,
        );
    return effectiveLeadMinutes;
  }

  Future<List<int>> _storedTaskReminderLeadMinutes(Task task) async {
    try {
      final reminders =
          await ref.read(reminderRepositoryProvider).getByTaskId(task.id);
      return schedulableTaskReminderLeadMinutes(
        dueAt: task.dueAt,
        now: DateTime.now(),
        leadMinutes: reminders.map(
          (reminder) => task.dueAt.difference(reminder.remindAt).inMinutes,
        ),
      );
    } catch (_) {
      return const [];
    }
  }

  Future<void> _cancelReminderNotifications(String taskId) async {
    try {
      final reminders =
          await ref.read(reminderRepositoryProvider).getByTaskId(taskId);
      await NotificationScheduler.instance.cancelNotificationIds(
        reminders.map((reminder) => reminder.notificationId),
      );
    } catch (_) {
      // Tests and first-run local stores may not have a reminder table ready.
    }
  }
}
