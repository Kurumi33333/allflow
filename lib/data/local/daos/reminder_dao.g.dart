// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_dao.dart';

// ignore_for_file: type=lint
mixin _$ReminderDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalRemindersTable get localReminders => attachedDatabase.localReminders;
  ReminderDaoManager get managers => ReminderDaoManager(this);
}

class ReminderDaoManager {
  final _$ReminderDaoMixin _db;
  ReminderDaoManager(this._db);
  $$LocalRemindersTableTableManager get localReminders =>
      $$LocalRemindersTableTableManager(
          _db.attachedDatabase, _db.localReminders);
}
