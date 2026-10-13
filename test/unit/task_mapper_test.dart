import 'package:allflow/data/local/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:allflow/core/mappers/task_mapper.dart';
import 'package:drift/native.dart';

void main() {
  group('taskToJson', () {
    test('produces correct map with all fields', () {
      final now = DateTime(2026, 5, 15, 10, 0);
      final task = Task(
        id: 'test-1',
        userId: 'user-1',
        title: 'Test Task',
        dueAt: now,
        courseName: 'Math',
        courseId: 'course-1',
        isImportant: true,
        status: TaskStatus.pending,
        note: 'A note',
        createdAt: now,
        updatedAt: now,
      );
      final json = taskToJson(task);
      expect(json['id'], 'test-1');
      expect(json['user_id'], 'user-1');
      expect(json['title'], 'Test Task');
      expect(json['is_important'], true);
      expect(json['status'], 'pending');
      expect(json['course_id'], 'course-1');
      expect(json['note'], 'A note');
    });

    test('handles null fields', () {
      final now = DateTime(2026, 5, 15);
      final task = Task(
        id: 'test-2',
        userId: 'user-1',
        title: 'Minimal',
        dueAt: now,
        createdAt: now,
        updatedAt: now,
      );
      final json = taskToJson(task);
      expect(json['course_id'], isNull);
      expect(json['note'], isNull);
      expect(json['source_id'], isNull);
      expect(json['completed_at'], isNull);
    });

    test('serializes completed task correctly', () {
      final now = DateTime(2026, 5, 15);
      final completed = DateTime(2026, 5, 14, 18, 0);
      final task = Task(
        id: 'test-3',
        userId: 'user-1',
        title: 'Done',
        dueAt: now,
        isCompleted: true,
        status: TaskStatus.completed,
        completedAt: completed,
        createdAt: now,
        updatedAt: now,
      );
      final json = taskToJson(task);
      expect(json['status'], 'completed');
      expect(json['completed_at'], completed.toUtc().toIso8601String());
    });

    test('serializes task dates as utc instants for remote sync', () {
      final dueAt = DateTime(2026, 6, 9, 13, 30);
      final createdAt = DateTime(2026, 6, 9, 9);
      final deletedAt = DateTime(2026, 6, 9, 10);
      final task = Task(
        id: 'task-timezone',
        userId: 'user-1',
        title: '答辩',
        dueAt: dueAt,
        deletedAt: deletedAt,
        createdAt: createdAt,
        updatedAt: createdAt,
      );

      final json = taskToJson(task);

      expect(json['due_at'], dueAt.toUtc().toIso8601String());
      expect(json['deleted_at'], deletedAt.toUtc().toIso8601String());
      expect(json['created_at'], createdAt.toUtc().toIso8601String());
      expect(json['updated_at'], createdAt.toUtc().toIso8601String());
    });

    test('serializes checklist items for remote sync', () {
      final task = Task(
        id: 'task-checklist',
        userId: 'user-1',
        title: '准备演示',
        dueAt: DateTime(2026, 10, 20),
        checklistItems: const [
          TaskChecklistItem(id: 'step-1', title: '整理材料'),
          TaskChecklistItem(
            id: 'step-2',
            title: '彩排',
            isCompleted: true,
          ),
        ],
      );

      expect(taskToJson(task)['checklist_items'], [
        {'id': 'step-1', 'title': '整理材料', 'is_completed': false},
        {'id': 'step-2', 'title': '彩排', 'is_completed': true},
      ]);
    });
  });

  test('round-trips checklist items through local task storage', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final now = DateTime(2026, 10, 11, 12);
    final task = Task(
      id: 'task-checklist-local',
      userId: 'user-1',
      title: '准备演示',
      dueAt: now,
      checklistItems: const [
        TaskChecklistItem(id: 'step-1', title: '整理材料'),
        TaskChecklistItem(
          id: 'step-2',
          title: '彩排',
          isCompleted: true,
        ),
      ],
      createdAt: now,
      updatedAt: now,
    );

    await database.taskDao.insert(taskToCompanion(task));
    final row = await database.taskDao.getById(task.id);

    expect(
      localTaskToModel(row!).checklistItems.map((item) => item.toJson()),
      task.checklistItems.map((item) => item.toJson()),
    );
  });

  test('ignores malformed checklist JSON without blocking task sync', () {
    expect(taskChecklistItemsFromJson('{bad json'), isEmpty);
    expect(taskChecklistItemsFromJson({'unexpected': true}), isEmpty);
    expect(
      taskChecklistItemsFromJson([
        {'id': 'ok', 'title': '有效步骤'},
        {'id': 'blank', 'title': '  '},
        {'title': '缺少 id'},
      ]).map((item) => item.toJson()),
      const [
        {'id': 'ok', 'title': '有效步骤', 'is_completed': false},
      ],
    );
  });

  group('TaskStatus', () {
    test('has correct enum values', () {
      expect(TaskStatus.values.length, 3);
      expect(TaskStatus.pending.name, 'pending');
      expect(TaskStatus.completed.name, 'completed');
      expect(TaskStatus.overdue.name, 'overdue');
    });
  });
}
