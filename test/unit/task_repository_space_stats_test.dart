import 'package:allflow/core/mappers/task_mapper.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('space task stats include tasks beyond the task-list limit', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = TaskRepository(db);
    final now = DateTime(2026, 10, 11, 12);
    final tasks = [
      for (var index = 0; index < 205; index++)
        Task(
          id: 'pending-$index',
          userId: 'user-1',
          title: '待办 $index',
          dueAt: now,
          spaceId: 'space-1',
          createdAt: now,
          updatedAt: now,
        ),
      for (var index = 0; index < 4; index++)
        Task(
          id: 'completed-$index',
          userId: 'user-1',
          title: '已完成 $index',
          dueAt: now,
          spaceId: 'space-1',
          isCompleted: true,
          status: TaskStatus.completed,
          completedAt: now,
          createdAt: now,
          updatedAt: now,
        ),
      Task(
        id: 'deleted',
        userId: 'user-1',
        title: '已删除',
        dueAt: now,
        spaceId: 'space-1',
        deletedAt: now,
        createdAt: now,
        updatedAt: now,
      ),
      Task(
        id: 'personal',
        userId: 'user-1',
        title: '个人任务',
        dueAt: now,
        createdAt: now,
        updatedAt: now,
      ),
      Task(
        id: 'empty-space',
        userId: 'user-1',
        title: '无效空间任务',
        dueAt: now,
        spaceId: '',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    for (var offset = 0; offset < tasks.length; offset += 20) {
      final end = offset + 20 < tasks.length ? offset + 20 : tasks.length;
      await db.taskDao.upsertAll(
        tasks.sublist(offset, end).map(taskToCompanion).toList(growable: false),
      );
    }

    final stats = await repository.watchSpaceTaskStats().first;

    expect(stats['space-1']?.pendingCount, 205);
    expect(stats['space-1']?.completedCount, 4);
    expect(stats, hasLength(1));
  });
}
