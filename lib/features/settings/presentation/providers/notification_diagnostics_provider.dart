import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/models/reminder.dart';
import 'package:allflow/services/notifications/notification_action_diagnostics.dart';
import 'package:allflow/services/notifications/notification_diagnostics.dart';
import 'package:allflow/services/notifications/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationDiagnosticsProvider =
    FutureProvider.autoDispose<NotificationDiagnostics>((ref) async {
  final remindersFuture = ref.watch(reminderRepositoryProvider).getFuture();
  final notificationsEnabledFuture =
      NotificationService.instance.areNotificationsEnabled();
  final canScheduleExactFuture =
      NotificationService.instance.canScheduleExactNotifications();
  final systemPendingCountFuture =
      NotificationService.instance.pendingNotificationCount();
  final lastActionFuture = NotificationActionDiagnosticsStore.loadLast();

  return buildNotificationDiagnostics(
    reminders: await remindersFuture,
    notificationsEnabled: await notificationsEnabledFuture,
    exactAlarmPermissionGranted: await canScheduleExactFuture,
    systemPendingCount: await systemPendingCountFuture,
    lastAction: await lastActionFuture,
  );
});

NotificationDiagnostics buildNotificationDiagnostics({
  required List<Reminder> reminders,
  required bool notificationsEnabled,
  required bool exactAlarmPermissionGranted,
  required int systemPendingCount,
  NotificationActionDiagnostic? lastAction,
}) {
  final sortedReminders = [...reminders]
    ..sort((a, b) => a.remindAt.compareTo(b.remindAt));
  final nextReminder = sortedReminders.isEmpty ? null : sortedReminders.first;

  return NotificationDiagnostics(
    notificationsEnabled: notificationsEnabled,
    systemPendingCount: systemPendingCount,
    localFutureReminderCount: sortedReminders.length,
    scheduleModeLabel: exactAlarmPermissionGranted
        ? 'exactAllowWhileIdle'
        : 'inexactAllowWhileIdle',
    exactAlarmRequired: !exactAlarmPermissionGranted,
    exactAlarmPermissionGranted: exactAlarmPermissionGranted,
    lastActionId: lastAction?.actionId,
    lastActionOutcome: lastAction?.outcome,
    lastActionTaskId: lastAction?.taskId,
    lastActionAt: lastAction?.handledAt,
    lastActionError: lastAction?.error,
    nextReminderAt: nextReminder?.remindAt,
    nextNotificationId: nextReminder?.notificationId,
  );
}
