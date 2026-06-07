// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_task_dao.dart';

// ignore_for_file: type=lint
mixin _$SharedTaskDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalSharedTasksTable get localSharedTasks =>
      attachedDatabase.localSharedTasks;
  $LocalSharedTaskReceiptsTable get localSharedTaskReceipts =>
      attachedDatabase.localSharedTaskReceipts;
  $LocalSharedTaskUpdateEventsTable get localSharedTaskUpdateEvents =>
      attachedDatabase.localSharedTaskUpdateEvents;
  SharedTaskDaoManager get managers => SharedTaskDaoManager(this);
}

class SharedTaskDaoManager {
  final _$SharedTaskDaoMixin _db;
  SharedTaskDaoManager(this._db);
  $$LocalSharedTasksTableTableManager get localSharedTasks =>
      $$LocalSharedTasksTableTableManager(
          _db.attachedDatabase, _db.localSharedTasks);
  $$LocalSharedTaskReceiptsTableTableManager get localSharedTaskReceipts =>
      $$LocalSharedTaskReceiptsTableTableManager(
          _db.attachedDatabase, _db.localSharedTaskReceipts);
  $$LocalSharedTaskUpdateEventsTableTableManager
      get localSharedTaskUpdateEvents =>
          $$LocalSharedTaskUpdateEventsTableTableManager(
              _db.attachedDatabase, _db.localSharedTaskUpdateEvents);
}
