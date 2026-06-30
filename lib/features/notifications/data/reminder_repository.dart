import 'package:uuid/uuid.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/models/reminder.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/core/mappers/reminder_mapper.dart';
import 'package:allflow/services/notifications/notification_id_generator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return ReminderRepository(ref.watch(appDatabaseProvider));
});

class ReminderRepository {
  ReminderRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();

  Future<List<Reminder>> getByTaskId(String taskId) async {
    final rows = await _db.reminderDao.getByTaskId(taskId);
    return rows.map(localReminderToModel).toList();
  }

  Future<List<Reminder>> getFuture({DateTime? now}) async {
    final rows = await _db.reminderDao.getFuture(now ?? DateTime.now());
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

  Future<void> replaceForTask({
    required Task task,
    required Iterable<int> leadMinutes,
  }) async {
    await deleteByTaskId(task.id);
    for (final minutes in leadMinutes) {
      await create(
        Reminder(
          id: '',
          taskId: task.id,
          userId: task.userId,
          remindAt: task.dueAt.subtract(Duration(minutes: minutes)),
          reminderType: ReminderType.custom,
          notificationId: NotificationIdGenerator.leadBefore(
            task.id,
            minutes,
          ),
        ),
      );
    }
  }

  Future<Reminder> replaceWithSingle({
    required Task task,
    required DateTime remindAt,
    required int notificationId,
  }) async {
    await deleteByTaskId(task.id);
    return create(
      Reminder(
        id: '',
        taskId: task.id,
        userId: task.userId,
        remindAt: remindAt,
        reminderType: ReminderType.custom,
        notificationId: notificationId,
      ),
    );
  }
}
