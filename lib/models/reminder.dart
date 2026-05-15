enum ReminderType {
  dayBefore,
  twoHoursBefore,
  overdue,
  custom,
}

class Reminder {
  Reminder({
    required this.id,
    required this.taskId,
    required this.userId,
    required this.remindAt,
    required this.reminderType,
    required this.notificationId,
    this.isScheduled = false,
  });

  final String id;
  final String taskId;
  final String userId;
  final DateTime remindAt;
  final ReminderType reminderType;
  final int notificationId;
  final bool isScheduled;
}
