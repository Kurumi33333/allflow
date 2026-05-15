import 'package:drift/drift.dart';

class LocalReminders extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text()();
  TextColumn get userId => text()();
  DateTimeColumn get remindAt => dateTime()();
  TextColumn get reminderType => text()();
  IntColumn get notificationId => integer()();
  BoolColumn get isScheduled => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'local_reminders';
}
