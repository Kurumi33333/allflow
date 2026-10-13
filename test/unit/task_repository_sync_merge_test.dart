import 'dart:convert';

import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late TaskRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = TaskRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('create then repeated update keeps a single pending create op',
      () async {
    final created = await repository.create(
      Task(
        id: '',
        userId: 'user-1',
        title: '原始任务',
        dueAt: DateTime(2026, 6, 2, 18),
      ),
    );

    await repository.update(created.copyWith(title: '第二版'));
    await repository.update(created.copyWith(title: '最终版'));

    final ops = await db.syncOperationDao.getPending();
    final taskOps = ops.where((op) => op.entityType == 'task').toList();
    final courseOps = ops.where((op) => op.entityType == 'course').toList();
    expect(taskOps, hasLength(1));
    expect(courseOps, isEmpty);
    expect(taskOps.single.operation, 'create');
    expect(
      jsonDecode(taskOps.single.payloadJson)['title'],
      '最终版',
    );
  });

  test('create payload stores recurrence rule for remote sync', () async {
    final created = await repository.create(
      Task(
        id: '',
        userId: 'user-1',
        title: '每日复习',
        dueAt: DateTime(2026, 6, 2, 18),
        recurrenceRule: TaskRecurrenceRule.daily(),
        checklistItems: const [
          TaskChecklistItem(id: 'step-1', title: '复习旧词'),
        ],
      ),
    );

    final stored = await repository.getById(created.id);
    final ops = await db.syncOperationDao.getPending();
    final payload = jsonDecode(
            ops.where((op) => op.entityType == 'task').single.payloadJson)
        as Map<String, dynamic>;

    expect(stored?.recurrenceRule?.label, '每天');
    expect(payload['recurrence_rule'], {
      'type': 'daily',
      'interval': 1,
      'unit': 'day',
    });
    expect(payload['checklist_items'], [
      {'id': 'step-1', 'title': '复习旧词', 'is_completed': false},
    ]);
  });

  test('create then delete removes the pending remote op entirely', () async {
    final created = await repository.create(
      Task(
        id: '',
        userId: 'user-1',
        title: '临时任务',
        dueAt: DateTime(2026, 6, 2, 18),
      ),
    );

    await repository.softDelete(created.id);

    final ops = await db.syncOperationDao.getPending();
    expect(ops.where((op) => op.entityType == 'task'), isEmpty);
    expect(ops.where((op) => op.entityType == 'course'), isEmpty);
  });

  test('update then delete keeps a single pending delete op', () async {
    final now = DateTime(2026, 6, 2, 10);
    await db.taskDao.insert(
      LocalTasksCompanion.insert(
        id: 'task-1',
        userId: 'user-1',
        title: '已同步任务',
        dueAt: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await repository.update(
      Task(
        id: 'task-1',
        userId: 'user-1',
        title: '更新后任务',
        dueAt: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await repository.softDelete('task-1');

    final ops = await db.syncOperationDao.getPending();
    final taskOps = ops.where((op) => op.entityType == 'task').toList();
    expect(taskOps, hasLength(1));
    expect(taskOps.single.operation, 'delete');
    final payload =
        jsonDecode(taskOps.single.payloadJson) as Map<String, dynamic>;
    expect(payload['id'], 'task-1');
    expect(payload['user_id'], 'user-1');
    expect(payload['deleted_at'], isNotNull);
    expect(payload['updated_at'], isNotNull);
  });

  test(
      'soft delete updates local timestamp so pull cannot revive old remote row',
      () async {
    final oldUpdatedAt = DateTime(2026, 6, 2, 10);
    await db.taskDao.insert(
      LocalTasksCompanion.insert(
        id: 'task-soft-delete',
        userId: 'user-1',
        title: '待删除任务',
        dueAt: oldUpdatedAt,
        createdAt: oldUpdatedAt,
        updatedAt: oldUpdatedAt,
      ),
    );

    await repository.softDelete('task-soft-delete');

    final deleted = await db.taskDao.getById('task-soft-delete');
    expect(deleted?.deletedAt, isNotNull);
    expect(deleted!.updatedAt.isAfter(oldUpdatedAt), isTrue);
  });
}
