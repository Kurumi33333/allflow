import 'package:allflow/models/task.dart';
import 'package:allflow/services/notifications/notification_service.dart';
import 'package:allflow/services/notifications/notification_id_generator.dart';

class NotificationScheduler {
  NotificationScheduler._();
  static final NotificationScheduler instance = NotificationScheduler._();

  final _service = NotificationService.instance;

  Future<void> scheduleForTask(Task task) async {
    if (task.isCompleted || task.deletedAt != null) return;
    final now = DateTime.now();

    final dayBefore = task.dueAt.subtract(const Duration(days: 1));
    if (dayBefore.isAfter(now)) {
      await _service.scheduleNotification(
        id: NotificationIdGenerator.dayBefore(task.id),
        title: '任务提醒',
        body: '「${task.title}」将在明天到期',
        scheduledDate: dayBefore,
      );
    }

    final twoHoursBefore = task.dueAt.subtract(const Duration(hours: 2));
    if (twoHoursBefore.isAfter(now)) {
      await _service.scheduleNotification(
        id: NotificationIdGenerator.twoHoursBefore(task.id),
        title: '任务即将到期',
        body: '「${task.title}」将在 2 小时后到期',
        scheduledDate: twoHoursBefore,
      );
    }
  }

  Future<void> scheduleOverdueReminder(Task task) async {
    if (task.isCompleted || task.deletedAt != null) return;
    final tomorrow = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day + 1,
      9,
      0,
    );
    await _service.scheduleNotification(
      id: NotificationIdGenerator.overdue(task.id),
      title: '任务已逾期',
      body: '「${task.title}」已逾期，请尽快处理',
      scheduledDate: tomorrow,
    );
  }

  Future<void> cancelForTask(String taskId) async {
    await _service.cancelAllForTask(taskId);
  }

  Future<void> rebuildForTask(Task task) async {
    await cancelForTask(task.id);
    if (!task.isCompleted && task.deletedAt == null) {
      await scheduleForTask(task);
      if (task.dueAt.isBefore(DateTime.now())) {
        await scheduleOverdueReminder(task);
      }
    }
  }

  Future<void> rebuildAll(List<Task> tasks) async {
    await _service.cancelAll();
    for (final task in tasks) {
      if (!task.isCompleted && task.deletedAt == null) {
        await scheduleForTask(task);
        if (task.dueAt.isBefore(DateTime.now())) {
          await scheduleOverdueReminder(task);
        }
      }
    }
  }
}
