import 'dart:ui';

import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/spaces/data/shared_task_repository.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/notifications/notification_action_diagnostics.dart';
import 'package:allflow/services/notifications/notification_action_ids.dart';
import 'package:allflow/services/notifications/notification_id_generator.dart';
import 'package:allflow/services/notifications/notification_scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> notificationTaskActionBackground(
    NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await handleNotificationTaskAction(response);
}

Future<void> handleNotificationTaskAction(
  NotificationResponse response, {
  AppDatabase? database,
  NotificationTaskActionScheduler? scheduler,
  DateTime? now,
}) async {
  final ownsDatabase = database == null;
  final db = database ?? AppDatabase();
  final handledAt = now ?? DateTime.now();
  final actionId = response.actionId ?? 'unknown';
  final taskId = taskIdFromNotificationPayload(response.payload);
  try {
    final outcome = await NotificationTaskActionHandler(
      taskRepository: TaskRepository(db),
      reminderRepository: ReminderRepository(db),
      sharedTaskRepository: SharedTaskRepository(db),
      scheduler: scheduler ?? const DefaultNotificationTaskActionScheduler(),
    ).handle(response, now: handledAt);
    await _recordActionDiagnosticSafely(
      NotificationActionDiagnostic(
        actionId: actionId,
        outcome: outcome.label,
        handledAt: handledAt,
        taskId: taskId,
      ),
    );
  } catch (error) {
    await _recordActionDiagnosticSafely(
      NotificationActionDiagnostic(
        actionId: actionId,
        outcome: NotificationTaskActionOutcome.failed.label,
        handledAt: handledAt,
        taskId: taskId,
        error: error.toString(),
      ),
    );
    rethrow;
  } finally {
    if (ownsDatabase) await db.close();
  }
}

Future<void> _recordActionDiagnosticSafely(
  NotificationActionDiagnostic diagnostic,
) async {
  try {
    await NotificationActionDiagnosticsStore.save(diagnostic);
  } catch (error, stackTrace) {
    AppLog.error(
      'notification',
      'record action diagnostic failed',
      error,
      stackTrace,
    );
  }
}

class NotificationTaskActionHandler {
  const NotificationTaskActionHandler({
    required this.taskRepository,
    required this.reminderRepository,
    required this.sharedTaskRepository,
    required this.scheduler,
  });

  final TaskRepository taskRepository;
  final ReminderRepository reminderRepository;
  final SharedTaskRepository sharedTaskRepository;
  final NotificationTaskActionScheduler scheduler;

  Future<NotificationTaskActionOutcome> handle(
    NotificationResponse response, {
    DateTime? now,
  }) async {
    final taskId = taskIdFromNotificationPayload(response.payload);
    if (taskId == null) return NotificationTaskActionOutcome.invalidPayload;

    final actionId = response.actionId;
    final effectiveNow = now ?? DateTime.now();
    if (actionId == NotificationActionIds.completeTask) {
      return _completeTask(taskId, now: effectiveNow);
    }
    if (actionId == NotificationActionIds.snooze10Minutes) {
      return _snoozeTask(taskId, now: effectiveNow);
    }
    return NotificationTaskActionOutcome.unsupportedAction;
  }

  Future<NotificationTaskActionOutcome> _completeTask(
    String taskId, {
    required DateTime now,
  }) async {
    final task = await taskRepository.getById(taskId);
    if (!_canHandle(task)) return NotificationTaskActionOutcome.ignored;

    final leadMinutes = await _storedLeadMinutes(task!, now: now);
    await _cancelTaskReminders(task.id);
    await reminderRepository.deleteByTaskId(task.id);
    await taskRepository.complete(task.id);
    await _recordSharedTaskCompletion(task);
    await _createNextRecurringTask(
      source: task,
      leadMinutes: leadMinutes,
      now: now,
    );
    return NotificationTaskActionOutcome.completed;
  }

  Future<NotificationTaskActionOutcome> _snoozeTask(
    String taskId, {
    required DateTime now,
  }) async {
    final task = await taskRepository.getById(taskId);
    if (!_canHandle(task)) return NotificationTaskActionOutcome.ignored;

    await _cancelTaskReminders(task!.id);
    final remindAt = now.add(
      const Duration(minutes: NotificationSnoozePresets.quickSnoozeMinutes),
    );
    final notificationId = NotificationIdGenerator.generate(
      task.id,
      'snooze_${remindAt.millisecondsSinceEpoch}',
    );
    await reminderRepository.replaceWithSingle(
      task: task,
      remindAt: remindAt,
      notificationId: notificationId,
    );
    final scheduled = await scheduler.scheduleSnoozedReminder(task, remindAt);
    return scheduled
        ? NotificationTaskActionOutcome.snoozed
        : NotificationTaskActionOutcome.failed;
  }

  Future<void> _cancelTaskReminders(String taskId) async {
    final reminders = await reminderRepository.getByTaskId(taskId);
    await scheduler.cancelNotificationIds(
      reminders.map((reminder) => reminder.notificationId),
    );
    await scheduler.cancelForTask(taskId);
  }

  Future<List<int>> _storedLeadMinutes(Task task,
      {required DateTime now}) async {
    final reminders = await reminderRepository.getByTaskId(task.id);
    return schedulableTaskReminderLeadMinutes(
      dueAt: task.dueAt,
      now: now,
      leadMinutes: reminders.map(
        (reminder) => task.dueAt.difference(reminder.remindAt).inMinutes,
      ),
    );
  }

  Future<void> _recordSharedTaskCompletion(Task task) async {
    final sharedTaskId = task.sharedTaskId;
    if (sharedTaskId == null || sharedTaskId.trim().isEmpty) return;
    try {
      await sharedTaskRepository.recordCompletion(
        sharedTaskId: sharedTaskId,
        userId: task.userId,
      );
    } catch (_) {
      // Notification actions must still complete personal tasks offline.
    }
  }

  Future<void> _createNextRecurringTask({
    required Task source,
    required List<int> leadMinutes,
    required DateTime now,
  }) async {
    final rule = source.recurrenceRule;
    if (rule == null) return;
    if (await taskRepository.hasRecurrenceChild(source.id)) return;

    final next = await taskRepository.create(
      Task(
        id: '',
        userId: source.userId,
        title: source.title,
        dueAt: rule.nextDueAtAfter(source.dueAt, now),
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
      ),
    );
    await reminderRepository.replaceForTask(
      task: next,
      leadMinutes: leadMinutes,
    );
    await scheduler.rebuildForTask(next, leadMinutes: leadMinutes);
  }

  bool _canHandle(Task? task) {
    return task != null && !task.isCompleted && task.deletedAt == null;
  }
}

enum NotificationTaskActionOutcome {
  completed('完成成功'),
  snoozed('稍后提醒成功'),
  ignored('已忽略'),
  invalidPayload('无效负载'),
  unsupportedAction('未知动作'),
  failed('处理失败');

  const NotificationTaskActionOutcome(this.label);

  final String label;
}

abstract final class NotificationSnoozePresets {
  static const quickSnoozeMinutes = 10;
}

abstract class NotificationTaskActionScheduler {
  Future<void> cancelNotificationIds(Iterable<int> notificationIds);

  Future<void> cancelForTask(String taskId);

  Future<bool> scheduleSnoozedReminder(Task task, DateTime remindAt);

  Future<void> rebuildForTask(
    Task task, {
    Iterable<int> leadMinutes = taskReminderRequiredLeadMinutes,
  });
}

class DefaultNotificationTaskActionScheduler
    implements NotificationTaskActionScheduler {
  const DefaultNotificationTaskActionScheduler();

  @override
  Future<void> cancelNotificationIds(Iterable<int> notificationIds) {
    return NotificationScheduler.instance.cancelNotificationIds(
      notificationIds,
    );
  }

  @override
  Future<void> cancelForTask(String taskId) {
    return NotificationScheduler.instance.cancelForTask(taskId);
  }

  @override
  Future<bool> scheduleSnoozedReminder(Task task, DateTime remindAt) {
    return NotificationScheduler.instance.scheduleSnoozedReminder(
      task,
      remindAt,
    );
  }

  @override
  Future<void> rebuildForTask(
    Task task, {
    Iterable<int> leadMinutes = taskReminderRequiredLeadMinutes,
  }) async {
    await NotificationScheduler.instance.rebuildForTask(
      task,
      leadMinutes: leadMinutes,
    );
  }
}

String? taskIdFromNotificationPayload(String? payload) {
  if (payload == null || !payload.startsWith('task:')) return null;
  final taskId = payload.substring('task:'.length).trim();
  return taskId.isEmpty ? null : taskId;
}
