import 'package:uuid/uuid.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/models/reminder.dart';
import 'package:allflow/core/mappers/reminder_mapper.dart';

class ReminderRepository {
  ReminderRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();

  Future<List<Reminder>> getByTaskId(String taskId) async {
    final rows = await _db.reminderDao.getByTaskId(taskId);
    return rows.map(localReminderToModel).toList();
  }

  Stream<List<Reminder>> watchByTaskId(String taskId) {
    return _db.reminderDao.watchByTaskId(taskId).map(
          (rows) => rows.map(localReminderToModel).toList(),
        );
  }

  Future<Reminder> create(Reminder reminder) async {
    final r = Reminder(
      id: reminder.id.isEmpty ? _uuid.v4() : reminder.id,
      taskId: reminder.taskId,
      userId: reminder.userId,
      remindAt: reminder.remindAt,
      reminderType: reminder.reminderType,
      notificationId: reminder.notificationId,
      isScheduled: reminder.isScheduled,
    );
    await _db.reminderDao.insert(reminderToCompanion(r));
    return r;
  }

  Future<void> deleteByTaskId(String taskId) async {
    await _db.reminderDao.deleteByTaskId(taskId);
  }
}
