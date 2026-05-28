import 'package:drift/drift.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/local/tables/local_reminders.dart';

part 'reminder_dao.g.dart';

@DriftAccessor(tables: [LocalReminders])
class ReminderDao extends DatabaseAccessor<AppDatabase>
    with _$ReminderDaoMixin {
  ReminderDao(super.db);

  Future<List<LocalReminder>> getByTaskId(String taskId) =>
      (select(localReminders)..where((t) => t.taskId.equals(taskId))).get();

  Stream<List<LocalReminder>> watchByTaskId(String taskId) =>
      (select(localReminders)..where((t) => t.taskId.equals(taskId))).watch();

  Future<int> insert(LocalRemindersCompanion entry) =>
      into(localReminders).insert(entry);

  Future<int> deleteByTaskId(String taskId) =>
      (delete(localReminders)..where((t) => t.taskId.equals(taskId))).go();
}
