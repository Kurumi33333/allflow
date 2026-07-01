import 'package:allflow/core/logging/app_log.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/features/tasks/presentation/providers/task_category_analysis_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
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
    Iterable<int> reminderLeadMinutes = taskReminderRequiredLeadMinutes,
  }) async {
    final created = await ref.read(todayTasksProvider.notifier).addTask(task);
    AppLog.fireAndReport(
      ref.read(taskCategoryAnalysisProvider.notifier).classifyIfNeeded(created),
      module: 'task',
      operation: 'category classification failed',
    );
    AppLog.fireAndReport(
      _syncTaskReminders(created, reminderLeadMinutes),
      module: 'task',
      operation: 'create reminder sync failed',
    );
    return created;
  }

  Future<void> _syncTaskReminders(
    Task task,
    Iterable<int> reminderLeadMinutes,
  ) async {
    final effectiveLeadMinutes = await _replaceTaskRemindersSafely(
      task,
      reminderLeadMinutes,
    );
    await _rebuildReminderNotifications(
      task,
      leadMinutes: effectiveLeadMinutes,
    );
  }

  Future<void> _rebuildReminderNotifications(
    Task task, {
    required Iterable<int> leadMinutes,
  }) async {
    try {
      await NotificationScheduler.instance.rebuildForTask(
        task,
        leadMinutes: leadMinutes,
      );
    } catch (_) {
      // Saving the task must not depend on Android notification permissions.
    }
  }

  Future<List<int>> _replaceTaskRemindersSafely(
    Task task,
    Iterable<int> leadMinutes,
  ) async {
    try {
      return await _replaceTaskReminders(task, leadMinutes);
    } catch (_) {
      return schedulableTaskReminderLeadMinutes(
        dueAt: task.dueAt,
        now: DateTime.now(),
        leadMinutes: leadMinutes,
      );
    }
  }

  Future<void> setComplete(Task task, bool isCompleted) async {
    final leadMinutes = await _storedTaskReminderLeadMinutes(task);
    final updatedTask = task.copyWith(
      isCompleted: isCompleted,
      status: isCompleted ? TaskStatus.completed : TaskStatus.pending,
      completedAt: isCompleted ? DateTime.now() : null,
    );
    await ref.read(todayTasksProvider.notifier).updateTask(updatedTask);
    await _cancelReminderNotifications(updatedTask.id);
    await _rebuildReminderNotifications(
      updatedTask,
      leadMinutes: leadMinutes,
    );
    if (isCompleted) {
      await _recordSharedTaskCompletion(updatedTask);
      await _createNextRecurringTask(
        source: task,
        reminderLeadMinutes: leadMinutes,
      );
    }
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
    AppLog.fireAndReport(
      _syncUpdatedTaskReminders(task, reminderLeadMinutes),
      module: 'task',
      operation: 'update reminder sync failed',
    );
  }

  Future<void> _syncUpdatedTaskReminders(
    Task task,
    Iterable<int>? reminderLeadMinutes,
  ) async {
    final effectiveLeadMinutes = reminderLeadMinutes == null
        ? await _storedTaskReminderLeadMinutes(task)
        : await _replaceTaskRemindersSafely(task, reminderLeadMinutes);
    await _rebuildReminderNotifications(
      task,
      leadMinutes: effectiveLeadMinutes,
    );
  }

  Future<void> _createNextRecurringTask({
    required Task source,
    required Iterable<int> reminderLeadMinutes,
  }) async {
    final rule = source.recurrenceRule;
    if (rule == null) return;
    final repo = ref.read(taskRepositoryProvider);
    if (await repo.hasRecurrenceChild(source.id)) return;
    final next = Task(
      id: '',
      userId: source.userId,
      title: source.title,
      dueAt: rule.nextDueAtAfter(source.dueAt, DateTime.now()),
      courseId: source.courseId,
      courseName: source.courseName,
      isImportant: source.isImportant,
      note: source.note,
      sourceId: source.sourceId,
      sourceText: source.sourceText,
      recurrenceRule: rule,
      recurrenceSourceTaskId: source.id,
    );
    await createTask(next, reminderLeadMinutes: reminderLeadMinutes);
  }

  Future<void> toggleImportant(Task task) async {
    final updatedTask = task.copyWith(isImportant: !task.isImportant);
    await ref.read(todayTasksProvider.notifier).updateTask(updatedTask);
    final leadMinutes = await _storedTaskReminderLeadMinutes(updatedTask);
    await _rebuildReminderNotifications(
      updatedTask,
      leadMinutes: leadMinutes,
    );
  }

  Future<void> _recordSharedTaskCompletion(Task task) async {
    final sharedTaskId = task.sharedTaskId;
    if (sharedTaskId == null || sharedTaskId.trim().isEmpty) return;
    try {
      await ref.read(sharedTaskRepositoryProvider).recordCompletion(
            sharedTaskId: sharedTaskId,
            userId: task.userId,
          );
    } catch (_) {
      // Personal completion must not fail because shared activity write failed.
    }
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
