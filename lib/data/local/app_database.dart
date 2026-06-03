import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'package:allflow/data/local/tables/local_tasks.dart';
import 'package:allflow/data/local/tables/local_courses.dart';
import 'package:allflow/data/local/tables/local_sources.dart';
import 'package:allflow/data/local/tables/local_reminders.dart';
import 'package:allflow/data/local/tables/local_spaces.dart';
import 'package:allflow/data/local/tables/local_space_members.dart';
import 'package:allflow/data/local/tables/local_shared_tasks.dart';
import 'package:allflow/data/local/tables/local_shared_task_receipts.dart';
import 'package:allflow/data/local/tables/sync_operations.dart';

import 'package:allflow/data/local/daos/task_dao.dart';
import 'package:allflow/data/local/daos/course_dao.dart';
import 'package:allflow/data/local/daos/source_dao.dart';
import 'package:allflow/data/local/daos/reminder_dao.dart';
import 'package:allflow/data/local/daos/space_dao.dart';
import 'package:allflow/data/local/daos/shared_task_dao.dart';
import 'package:allflow/data/local/daos/sync_operation_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    LocalTasks,
    LocalCourses,
    LocalSources,
    LocalReminders,
    LocalSpaces,
    LocalSpaceMembers,
    LocalSharedTasks,
    LocalSharedTaskReceipts,
    SyncOperations,
  ],
  daos: [
    TaskDao,
    CourseDao,
    SourceDao,
    ReminderDao,
    SpaceDao,
    SharedTaskDao,
    SyncOperationDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'allflow.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
