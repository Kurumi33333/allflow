enum NotificationTestResult {
  submitted,
  permissionDenied,
  serviceUnavailable,
}

class NotificationDiagnostics {
  const NotificationDiagnostics({
    required this.notificationsEnabled,
    required this.systemPendingCount,
    required this.localFutureReminderCount,
    required this.scheduleModeLabel,
    required this.exactAlarmRequired,
    required this.exactAlarmPermissionGranted,
    this.lastActionId,
    this.lastActionOutcome,
    this.lastActionTaskId,
    this.lastActionAt,
    this.lastActionError,
    this.nextReminderAt,
    this.nextNotificationId,
  });

  final bool notificationsEnabled;
  final int systemPendingCount;
  final int localFutureReminderCount;
  final String scheduleModeLabel;
  final bool exactAlarmRequired;
  final bool exactAlarmPermissionGranted;
  final String? lastActionId;
  final String? lastActionOutcome;
  final String? lastActionTaskId;
  final DateTime? lastActionAt;
  final String? lastActionError;
  final DateTime? nextReminderAt;
  final int? nextNotificationId;

  bool get exactAlarmReady => exactAlarmPermissionGranted;
}
