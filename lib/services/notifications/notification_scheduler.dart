import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/models/reminder.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/notifications/notification_service.dart';
import 'package:allflow/services/notifications/notification_id_generator.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationScheduler {
  NotificationScheduler._();
  static final NotificationScheduler instance = NotificationScheduler._();

  final _service = NotificationService.instance;

  static List<int> schedulableLeadMinutes({
    required DateTime dueAt,
    required DateTime now,
    required Iterable<int> leadMinutes,
  }) {
    return normalizeRequiredTaskReminderLeadMinutes(leadMinutes)
        .where(
          (minutes) =>
              !dueAt.subtract(Duration(minutes: minutes)).isBefore(now),
        )
        .toList();
  }

  Future<bool> scheduleForTask(
    Task task, {
    Iterable<int> leadMinutes = taskReminderRequiredLeadMinutes,
    DateTime? now,
  }) async {
    if (task.isCompleted || task.deletedAt != null) return true;
    final effectiveNow = now ?? DateTime.now();
    var allScheduled = true;

    for (final minutes in schedulableLeadMinutes(
      dueAt: task.dueAt,
      now: effectiveNow,
      leadMinutes: leadMinutes,
    )) {
      final scheduled = await _service.scheduleNotification(
        id: NotificationIdGenerator.leadBefore(task.id, minutes),
        title: '任务提醒',
        body: _reminderBody(task.title, minutes),
        scheduledDate: task.dueAt.subtract(Duration(minutes: minutes)),
        payload: _taskPayload(task.id),
        includeTaskActions: true,
      );
      if (!scheduled) allScheduled = false;
    }
    return allScheduled;
  }

  Future<bool> scheduleSnoozedReminder(
    Task task,
    DateTime remindAt,
  ) async {
    if (task.isCompleted || task.deletedAt != null) return false;
    return _service.scheduleNotification(
      id: NotificationIdGenerator.generate(
        task.id,
        'snooze_${remindAt.millisecondsSinceEpoch}',
      ),
      title: '稍后提醒',
      body: '「${task.title}」需要处理',
      scheduledDate: remindAt,
      payload: _taskPayload(task.id),
      includeTaskActions: true,
    );
  }

  Future<void> rebuildPersistedReminders({
    required Iterable<Task> tasks,
    required Iterable<Reminder> reminders,
    Set<int>? alreadyPendingNotificationIds,
    DateTime? now,
  }) async {
    final effectiveNow = now ?? DateTime.now();
    final tasksById = {for (final task in tasks) task.id: task};

    for (final reminder in reminders) {
      if (reminder.remindAt.isBefore(effectiveNow)) continue;
      if (alreadyPendingNotificationIds?.contains(reminder.notificationId) ??
          false) {
        continue;
      }
      final task = tasksById[reminder.taskId];
      if (task == null || task.isCompleted || task.deletedAt != null) continue;

      final isSnoozed = reminder.notificationId ==
          NotificationIdGenerator.generate(
            task.id,
            'snooze_${reminder.remindAt.millisecondsSinceEpoch}',
          );
      final leadMinutes = task.dueAt.difference(reminder.remindAt).inMinutes;
      await _service.scheduleNotification(
        id: reminder.notificationId,
        title: isSnoozed ? '稍后提醒' : '任务提醒',
        body: isSnoozed
            ? '「${task.title}」需要处理'
            : _reminderBody(task.title, leadMinutes),
        scheduledDate: reminder.remindAt,
        payload: _taskPayload(task.id),
        includeTaskActions: true,
      );
    }
  }

  Future<bool> scheduleOverdueReminder(Task task) async {
    if (task.isCompleted || task.deletedAt != null) return true;
    final tomorrow = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day + 1,
      9,
      0,
    );
    return _service.scheduleNotification(
      id: NotificationIdGenerator.overdue(task.id),
      title: '任务已逾期',
      body: '「${task.title}」已逾期，请尽快处理',
      scheduledDate: tomorrow,
      payload: _taskPayload(task.id),
      includeTaskActions: true,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelForTask(String taskId) async {
    await _service.cancelAllForTask(taskId);
  }

  Future<void> cancelNotificationIds(Iterable<int> notificationIds) async {
    await _service.cancelNotifications(notificationIds);
  }

  Future<bool> rebuildForTask(
    Task task, {
    Iterable<int> leadMinutes = taskReminderRequiredLeadMinutes,
  }) async {
    await cancelForTask(task.id);
    if (task.isCompleted || task.deletedAt != null) return true;

    var allScheduled = await scheduleForTask(
      task,
      leadMinutes: leadMinutes,
    );
    if (task.dueAt.isBefore(DateTime.now())) {
      final overdueScheduled = await scheduleOverdueReminder(task);
      allScheduled = overdueScheduled && allScheduled;
    }
    return allScheduled;
  }

  Future<void> rebuildAll(
    List<Task> tasks, {
    Iterable<int> leadMinutes = taskReminderRequiredLeadMinutes,
  }) async {
    await _service.cancelAll();
    for (final task in tasks) {
      if (!task.isCompleted && task.deletedAt == null) {
        await scheduleForTask(
          task,
          leadMinutes: leadMinutes,
        );
        if (task.dueAt.isBefore(DateTime.now())) {
          await scheduleOverdueReminder(task);
        }
      }
    }
  }

  static String _leadTimeLabel(int minutes) {
    return formatReminderLead(minutes).replaceFirst('提前 ', '');
  }

  static String _reminderBody(String title, int minutes) {
    if (minutes == 0) return '「$title」已到截止时间';
    return '「$title」将在 ${_leadTimeLabel(minutes)}后到期';
  }

  static String _taskPayload(String taskId) => 'task:$taskId';
}
