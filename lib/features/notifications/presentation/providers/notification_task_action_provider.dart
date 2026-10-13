import 'dart:async';

import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/notifications/data/notification_task_action_handler.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/features/tasks/presentation/providers/task_refresh_coordinator.dart';
import 'package:allflow/services/notifications/notification_service.dart';
import 'package:allflow/services/notifications/notification_id_generator.dart';
import 'package:allflow/services/notifications/notification_scheduler.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationTaskActionProvider =
    Provider<NotificationTaskActionController>((ref) {
  final controller = NotificationTaskActionController(
    ref: ref,
    database: ref.watch(appDatabaseProvider),
  );
  ref.onDispose(controller.dispose);
  return controller;
});

class NotificationTaskActionController {
  NotificationTaskActionController({
    required Ref ref,
    required AppDatabase database,
  })  : _ref = ref,
        _database = database {
    _subscription = NotificationService.instance.notificationResponses.listen(
      (response) => AppLog.fireAndReport(
        _handleNotificationResponse(
          _ref,
          response,
          database: _database,
          isDisposed: () => _disposed,
        ),
        module: 'notification',
        operation: 'foreground notification action failed',
      ),
    );
  }

  final Ref _ref;
  final AppDatabase _database;
  StreamSubscription<NotificationResponse>? _subscription;
  Future<void>? _reconciliation;
  bool _disposed = false;
  bool _hasReconciled = false;
  bool? _lastExactAlarmPermission;

  Future<void> synchronizeLocalReminders() async {
    final service = NotificationService.instance;
    await service.initialize();
    if (_disposed || !service.isAvailable) return;

    final canScheduleExact = await service.canScheduleExactNotifications();
    final inFlight = _reconciliation;
    if (inFlight != null) await inFlight;
    final permissionChanged =
        !_hasReconciled || canScheduleExact != _lastExactAlarmPermission;
    final alreadyPendingNotificationIds =
        permissionChanged ? null : await service.pendingNotificationIds();

    final reconciliation = _reconcileFromDatabase(
      alreadyPendingNotificationIds: alreadyPendingNotificationIds,
    );
    _reconciliation = reconciliation;
    try {
      await reconciliation;
      _lastExactAlarmPermission = canScheduleExact;
      _hasReconciled = true;
    } finally {
      if (identical(_reconciliation, reconciliation)) {
        _reconciliation = null;
      }
    }
  }

  Future<void> _reconcileFromDatabase({
    Set<int>? alreadyPendingNotificationIds,
  }) async {
    final reminderRepository = ReminderRepository(_database);
    final tasks = await TaskRepository(_database).getIncomplete();
    final now = DateTime.now();
    var reminders = await reminderRepository.getFuture(now: now);
    final tasksWithFutureReminders =
        reminders.map((reminder) => reminder.taskId).toSet();

    for (final task in tasks) {
      if (task.dueAt.isBefore(now)) {
        final overdueId = NotificationIdGenerator.overdue(task.id);
        if (alreadyPendingNotificationIds?.contains(overdueId) ?? false) {
          continue;
        }
        await NotificationScheduler.instance.scheduleOverdueReminder(task);
        continue;
      }

      if (tasksWithFutureReminders.contains(task.id)) continue;
      final leadMinutes = schedulableTaskReminderLeadMinutes(
        dueAt: task.dueAt,
        now: now,
        leadMinutes: taskReminderRequiredLeadMinutes,
      );
      await reminderRepository.replaceForTask(
        task: task,
        leadMinutes: leadMinutes,
      );
    }

    reminders = await reminderRepository.getFuture(now: now);
    await NotificationScheduler.instance.rebuildPersistedReminders(
      tasks: tasks,
      reminders: reminders,
      alreadyPendingNotificationIds: alreadyPendingNotificationIds,
      now: now,
    );
  }

  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _subscription = null;
  }
}

Future<void> _handleNotificationResponse(
  Ref ref,
  NotificationResponse response, {
  required AppDatabase database,
  required bool Function() isDisposed,
}) async {
  final taskId = taskIdFromNotificationPayload(response.payload);
  if (taskId == null) return;

  await handleNotificationTaskAction(response, database: database);
  if (isDisposed()) return;
  ref.read(taskRefreshCoordinatorProvider).refreshTasks();
}
