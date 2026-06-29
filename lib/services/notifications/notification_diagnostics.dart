class NotificationDiagnostics {
  const NotificationDiagnostics({
    required this.notificationsEnabled,
    required this.systemPendingCount,
    required this.localFutureReminderCount,
    required this.scheduleModeLabel,
    required this.exactAlarmRequired,
    this.nextReminderAt,
    this.nextNotificationId,
  });

  final bool notificationsEnabled;
  final int systemPendingCount;
  final int localFutureReminderCount;
  final String scheduleModeLabel;
  final bool exactAlarmRequired;
  final DateTime? nextReminderAt;
  final int? nextNotificationId;
}
