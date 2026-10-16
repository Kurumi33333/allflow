import 'package:allflow/core/logging/app_log.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/features/tasks/presentation/providers/task_category_analysis_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/data/shared_task_repository.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/services/notifications/notification_scheduler.dart';
import 'package:allflow/models/shared_task.dart';

final taskActionsProvider =
    NotifierProvider<TaskActionsNotifier, void>(TaskActionsNotifier.new);

class TaskActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<Task> createTask(
    Task task, {
    Iterable<int> reminderLeadMinutes = taskReminderRequiredLeadMinutes,
    void Function()? onReminderSchedulingFailed,
  }) async {
    final created = await ref.read(todayTasksProvider.notifier).addTask(task);
    AppLog.fireAndReport(
      ref.read(taskCategoryAnalysisProvider.notifier).classifyIfNeeded(created),
      module: 'task',
      operation: 'category classification failed',
    );
    _reportReminderScheduling(
      _syncTaskReminders(created, reminderLeadMinutes),
      onFailure: onReminderSchedulingFailed,
      operation: 'create reminder sync failed',
    );
    return created;
  }

  void _reportReminderScheduling(
    Future<bool> scheduling, {
    required void Function()? onFailure,
    required String operation,
  }) {
    AppLog.fireAndReport(
      _reportReminderSchedulingResult(scheduling, onFailure),
      module: 'task',
      operation: operation,
    );
  }

  Future<void> _reportReminderSchedulingResult(
    Future<bool> scheduling,
    void Function()? onFailure,
  ) async {
    var scheduled = false;
    try {
      scheduled = await scheduling;
    } catch (error, stackTrace) {
      AppLog.error(
        'task',
        'reminder scheduling failed',
        error,
        stackTrace,
      );
    }
    if (!scheduled) onFailure?.call();
  }

  Future<bool> _syncTaskReminders(
    Task task,
    Iterable<int> reminderLeadMinutes,
  ) async {
    final effectiveLeadMinutes = await _replaceTaskRemindersSafely(
      task,
      reminderLeadMinutes,
    );
    return _rebuildReminderNotifications(
      task,
      leadMinutes: effectiveLeadMinutes,
    );
  }

  Future<bool> _rebuildReminderNotifications(
    Task task, {
    required Iterable<int> leadMinutes,
  }) async {
    try {
      return await NotificationScheduler.instance.rebuildForTask(
        task,
        leadMinutes: leadMinutes,
      );
    } catch (_) {
      // Saving the task must not depend on Android notification permissions.
      return false;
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

  Future<TaskCompletionUndoReceipt?> completePendingTask(Task task) async {
    if (task.isCompleted || task.deletedAt != null) return null;
    final leadMinutes = await _storedTaskReminderLeadMinutes(task);
    final completedAt = DateTime.now();
    final completedTask = await ref
        .read(todayTasksProvider.notifier)
        .completePendingTask(task, completedAt: completedAt);
    if (completedTask == null) return null;

    await _cancelReminderNotifications(completedTask.id);
    await _rebuildReminderNotifications(
      completedTask,
      leadMinutes: leadMinutes,
    );
    final sharedTaskReceipt = await _recordSharedTaskCompletion(completedTask);
    Task? recurringChild;
    try {
      recurringChild = await _createNextRecurringTask(
        source: task,
        reminderLeadMinutes: leadMinutes,
      );
    } catch (error, stackTrace) {
      AppLog.error(
        'task',
        'recurring task creation failed after completion',
        error,
        stackTrace,
      );
    }
    return TaskCompletionUndoReceipt(
      originalTask: task,
      completedTask: completedTask,
      reminderLeadMinutes: leadMinutes,
      recurringChild: recurringChild,
      sharedTaskReceipt: sharedTaskReceipt,
    );
  }

  Future<TaskCompletionUndoResult> undoTaskCompletion(
    TaskCompletionUndoReceipt receipt,
  ) async {
    final restoredTask =
        await ref.read(todayTasksProvider.notifier).restoreCompletion(
              completedTask: receipt.completedTask,
              originalTask: receipt.originalTask,
            );
    if (restoredTask == null) {
      return const TaskCompletionUndoResult(taskRestored: false);
    }

    await _rebuildReminderNotifications(
      restoredTask,
      leadMinutes: receipt.reminderLeadMinutes,
    );

    bool? recurringChildRemoved;
    final child = receipt.recurringChild;
    if (child != null) {
      try {
        recurringChildRemoved = await ref
            .read(todayTasksProvider.notifier)
            .softDeleteCreatedRecurringChild(
              child: child,
              sourceTaskId: receipt.originalTask.id,
            );
        if (recurringChildRemoved) {
          await _cancelPlatformNotificationsAfterDelete(child.id);
        }
      } catch (error, stackTrace) {
        recurringChildRemoved = false;
        AppLog.error(
          'task',
          'recurring task cleanup failed during undo',
          error,
          stackTrace,
        );
      }
    }

    bool? sharedTaskStatusRestored;
    final sharedReceipt = receipt.sharedTaskReceipt;
    if (sharedReceipt != null) {
      try {
        sharedTaskStatusRestored = await ref
            .read(sharedTaskRepositoryProvider)
            .restoreCompletionStatus(sharedReceipt);
      } catch (error, stackTrace) {
        sharedTaskStatusRestored = false;
        AppLog.error(
          'task',
          'shared task status restore failed during undo',
          error,
          stackTrace,
        );
      }
    }

    return TaskCompletionUndoResult(
      taskRestored: true,
      recurringChildRemoved: recurringChildRemoved,
      sharedTaskStatusRestored: sharedTaskStatusRestored,
    );
  }

  Future<bool> reschedulePendingTask(Task task, DateTime dueAt) async {
    if (task.isCompleted || task.deletedAt != null) return false;
    final reminders =
        await ref.read(reminderRepositoryProvider).getByTaskId(task.id);
    final reminderLeadMinutes = normalizeTaskReminderLeadMinutes(
      reminders.map(
        (reminder) => task.dueAt.difference(reminder.remindAt).inMinutes,
      ),
    );
    final updatedTask = await ref
        .read(todayTasksProvider.notifier)
        .reschedulePendingTask(task, dueAt);
    if (updatedTask == null) return false;
    await _syncUpdatedTaskReminders(updatedTask, reminderLeadMinutes);
    return true;
  }

  Future<bool> deletePendingTask(Task task) async {
    if (task.isCompleted || task.deletedAt != null) return false;
    final deletion =
        await ref.read(todayTasksProvider.notifier).softDeletePendingTask(task);
    if (deletion == null) return false;

    await _cancelPlatformNotificationsAfterDelete(
      task.id,
      notificationIds: deletion.notificationIds,
    );
    return true;
  }

  Future<void> toggleComplete(Task task) async {
    await setComplete(task, !task.isCompleted);
  }

  Future<void> completeAssignedSharedTask(SharedTask sharedTask) async {
    final personalTask = (ref.read(todayTasksProvider).valueOrNull ?? const [])
        .where((task) => task.sharedTaskId == sharedTask.id)
        .firstOrNull;
    if (personalTask != null && !personalTask.isCompleted) {
      await setComplete(personalTask, true);
      return;
    }
    await ref.read(sharedTasksProvider.notifier).updateAssignedTaskStatus(
          sharedTask,
          SharedTaskStatus.completed,
        );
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
    void Function()? onReminderSchedulingFailed,
  }) async {
    await ref.read(todayTasksProvider.notifier).updateTask(task);
    _reportReminderScheduling(
      _syncUpdatedTaskReminders(task, reminderLeadMinutes),
      onFailure: onReminderSchedulingFailed,
      operation: 'update reminder sync failed',
    );
  }

  Future<void> toggleChecklistItem({
    required Task task,
    required String itemId,
  }) async {
    var currentTask = task;
    for (final candidate
        in ref.read(todayTasksProvider).valueOrNull ?? const <Task>[]) {
      if (candidate.id == task.id) {
        currentTask = candidate;
        break;
      }
    }

    final itemIndex =
        currentTask.checklistItems.indexWhere((item) => item.id == itemId);
    if (itemIndex < 0) return;
    final checklistItems = List.of(currentTask.checklistItems);
    final item = checklistItems[itemIndex];
    checklistItems[itemIndex] = item.copyWith(isCompleted: !item.isCompleted);
    await ref.read(todayTasksProvider.notifier).updateTask(
          currentTask.copyWith(checklistItems: checklistItems),
        );
  }

  Future<void> rescheduleTask(Task task, DateTime dueAt) async {
    final reminders =
        await ref.read(reminderRepositoryProvider).getByTaskId(task.id);
    final reminderLeadMinutes = normalizeTaskReminderLeadMinutes(
      reminders.map(
        (reminder) => task.dueAt.difference(reminder.remindAt).inMinutes,
      ),
    );
    final updatedTask = task.copyWith(dueAt: dueAt);
    await ref.read(todayTasksProvider.notifier).updateTask(updatedTask);
    await _syncUpdatedTaskReminders(updatedTask, reminderLeadMinutes);
  }

  Future<bool> _syncUpdatedTaskReminders(
    Task task,
    Iterable<int>? reminderLeadMinutes,
  ) async {
    final effectiveLeadMinutes = reminderLeadMinutes == null
        ? await _storedTaskReminderLeadMinutes(task)
        : await _replaceTaskRemindersSafely(task, reminderLeadMinutes);
    return _rebuildReminderNotifications(
      task,
      leadMinutes: effectiveLeadMinutes,
    );
  }

  Future<Task?> _createNextRecurringTask({
    required Task source,
    required Iterable<int> reminderLeadMinutes,
  }) async {
    final rule = source.recurrenceRule;
    if (rule == null) return null;
    final repo = ref.read(taskRepositoryProvider);
    if (await repo.hasRecurrenceChild(source.id)) return null;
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
      checklistItems: [
        for (final item in source.checklistItems)
          item.copyWith(isCompleted: false),
      ],
    );
    return createTask(next, reminderLeadMinutes: reminderLeadMinutes);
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

  Future<SharedTaskCompletionReceipt?> _recordSharedTaskCompletion(
    Task task,
  ) async {
    final sharedTaskId = task.sharedTaskId;
    if (sharedTaskId == null || sharedTaskId.trim().isEmpty) return null;
    try {
      return await ref
          .read(sharedTaskRepositoryProvider)
          .recordCompletionWithReceipt(
            sharedTaskId: sharedTaskId,
            userId: task.userId,
          );
    } catch (error, stackTrace) {
      AppLog.error(
        'task',
        'shared task completion update failed',
        error,
        stackTrace,
      );
      return null;
    }
  }

  Future<List<int>> _replaceTaskReminders(
    Task task,
    Iterable<int> leadMinutes,
  ) async {
    final savedLeadMinutes = normalizeRequiredTaskReminderLeadMinutes(
      leadMinutes,
    );
    await _cancelReminderNotifications(task.id);
    await ref.read(reminderRepositoryProvider).replaceForTask(
          task: task,
          leadMinutes: savedLeadMinutes,
        );
    return schedulableTaskReminderLeadMinutes(
      dueAt: task.dueAt,
      now: DateTime.now(),
      leadMinutes: savedLeadMinutes,
    );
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

  Future<void> _cancelPlatformNotificationsAfterDelete(
    String taskId, {
    Iterable<int>? notificationIds,
  }) async {
    if (notificationIds != null) {
      try {
        await NotificationScheduler.instance.cancelNotificationIds(
          notificationIds,
        );
      } catch (error, stackTrace) {
        AppLog.error(
          'task',
          'persisted notification cancellation failed after task deletion',
          error,
          stackTrace,
        );
      }
    }
    try {
      await NotificationScheduler.instance.cancelForTask(taskId);
    } catch (error, stackTrace) {
      AppLog.error(
        'task',
        'task notification cancellation failed after task deletion',
        error,
        stackTrace,
      );
    }
  }
}

class TaskCompletionUndoReceipt {
  const TaskCompletionUndoReceipt({
    required this.originalTask,
    required this.completedTask,
    required this.reminderLeadMinutes,
    required this.recurringChild,
    required this.sharedTaskReceipt,
  });

  final Task originalTask;
  final Task completedTask;
  final List<int> reminderLeadMinutes;
  final Task? recurringChild;
  final SharedTaskCompletionReceipt? sharedTaskReceipt;
}

class TaskCompletionUndoResult {
  const TaskCompletionUndoResult({
    required this.taskRestored,
    this.recurringChildRemoved,
    this.sharedTaskStatusRestored,
  });

  final bool taskRestored;
  final bool? recurringChildRemoved;
  final bool? sharedTaskStatusRestored;

  bool get completed =>
      taskRestored &&
      recurringChildRemoved != false &&
      sharedTaskStatusRestored != false;
}
