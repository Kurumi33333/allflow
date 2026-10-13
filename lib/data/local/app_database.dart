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
import 'package:allflow/data/local/tables/local_shared_task_update_events.dart';
import 'package:allflow/data/local/tables/local_space_task_templates.dart';
import 'package:allflow/data/local/tables/sync_operations.dart';
import 'package:allflow/data/local/tables/ai_parse_cache_entries.dart';
import 'package:allflow/data/local/tables/ocr_text_cache_entries.dart';

import 'package:allflow/data/local/daos/task_dao.dart';
import 'package:allflow/data/local/daos/course_dao.dart';
import 'package:allflow/data/local/daos/source_dao.dart';
import 'package:allflow/data/local/daos/reminder_dao.dart';
import 'package:allflow/data/local/daos/space_dao.dart';
import 'package:allflow/data/local/daos/shared_task_dao.dart';
import 'package:allflow/data/local/daos/space_task_template_dao.dart';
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
    LocalSharedTaskUpdateEvents,
    LocalSpaceTaskTemplates,
    SyncOperations,
    AiParseCacheEntries,
    OcrTextCacheEntries,
  ],
  daos: [
    TaskDao,
    CourseDao,
    SourceDao,
    ReminderDao,
    SpaceDao,
    SharedTaskDao,
    SpaceTaskTemplateDao,
    SyncOperationDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 11;

  Future<Set<String>> _columnNames(String tableName) async {
    final rows = await customSelect('PRAGMA table_info($tableName)').get();
    return {for (final row in rows) row.read<String>('name')};
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(localSharedTaskUpdateEvents);
          }
          if (from < 3) {
            await customStatement(
              'DELETE FROM local_shared_task_receipts '
              'WHERE rowid NOT IN ('
              'SELECT MIN(rowid) FROM local_shared_task_receipts '
              'GROUP BY shared_task_id, user_id'
              ')',
            );
            await customStatement(
              'CREATE UNIQUE INDEX IF NOT EXISTS '
              'local_shared_task_receipts_shared_task_user_idx '
              'ON local_shared_task_receipts (shared_task_id, user_id)',
            );
          }
          if (from < 4) {
            await m.addColumn(localSharedTasks, localSharedTasks.postedBy);
          }
          if (from < 5) {
            await m.addColumn(localSpaceMembers, localSpaceMembers.status);
            await m.addColumn(
              localSpaceMembers,
              localSpaceMembers.displayName,
            );
            await m.addColumn(localSpaceMembers, localSpaceMembers.avatarUrl);
            await m.addColumn(localSpaceMembers, localSpaceMembers.updatedAt);
            await m.addColumn(localSpaceMembers, localSpaceMembers.approvedBy);
            await m.addColumn(localSpaceMembers, localSpaceMembers.approvedAt);
            await m.addColumn(localSpaceMembers, localSpaceMembers.removedBy);
            await m.addColumn(localSpaceMembers, localSpaceMembers.removedAt);
          }
          if (from < 6) {
            await m.createTable(aiParseCacheEntries);
            await m.createTable(ocrTextCacheEntries);
            await customStatement(
              'CREATE INDEX IF NOT EXISTS local_tasks_deleted_due_idx '
              'ON local_tasks (deleted_at, due_at)',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS local_tasks_completed_due_idx '
              'ON local_tasks (is_completed, due_at)',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS '
              'local_shared_tasks_space_deleted_due_idx '
              'ON local_shared_tasks (space_id, deleted_at, due_at)',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS local_space_members_space_status_idx '
              'ON local_space_members (space_id, status)',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS local_space_members_user_status_idx '
              'ON local_space_members (user_id, status)',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS sync_operations_status_created_idx '
              'ON sync_operations (status, created_at)',
            );
            await customStatement(
              'CREATE INDEX IF NOT EXISTS '
              'sync_operations_entity_operation_status_created_idx '
              'ON sync_operations '
              '(entity_type, entity_id, operation, status, created_at)',
            );
          }
          if (from < 7) {
            await m.addColumn(localSpaceMembers, localSpaceMembers.pinnedAt);
          }
          if (from < 8) {
            await m.addColumn(localTasks, localTasks.recurrenceRule);
            await m.addColumn(localTasks, localTasks.recurrenceSourceTaskId);
          }
          if (from < 9) {
            final columns = await _columnNames('local_shared_tasks');
            if (!columns.contains('assignee_id')) {
              await m.addColumn(localSharedTasks, localSharedTasks.assigneeId);
            }
            if (!columns.contains('status')) {
              await m.addColumn(localSharedTasks, localSharedTasks.status);
            }
          }
          if (from < 10) {
            await m.createTable(localSpaceTaskTemplates);
            await customStatement(
              'CREATE INDEX IF NOT EXISTS '
              'local_space_task_templates_space_updated_idx '
              'ON local_space_task_templates (space_id, updated_at)',
            );
          }
          if (from < 11) {
            final columns = await _columnNames('local_tasks');
            if (!columns.contains('checklist_items')) {
              await m.addColumn(localTasks, localTasks.checklistItems);
            }
          }
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'allflow.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
