import 'package:allflow/models/reminder.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:drift/drift.dart';

ReminderType _reminderTypeFromString(String s) {
  return ReminderType.values.firstWhere(
    (e) => e.name == s,
    orElse: () => ReminderType.custom,
  );
}

Reminder localReminderToModel(LocalReminder row) {
  return Reminder(
    id: row.id,
    taskId: row.taskId,
    userId: row.userId,
    remindAt: row.remindAt,
    reminderType: _reminderTypeFromString(row.reminderType),
    notificationId: row.notificationId,
    isScheduled: row.isScheduled,
  );
}

LocalRemindersCompanion reminderToCompanion(Reminder r) {
  return LocalRemindersCompanion(
    id: Value(r.id),
    taskId: Value(r.taskId),
    userId: Value(r.userId),
    remindAt: Value(r.remindAt),
    reminderType: Value(r.reminderType.name),
    notificationId: Value(r.notificationId),
    isScheduled: Value(r.isScheduled),
  );
}
