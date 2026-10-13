import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
    await container.read(todayTasksProvider.future);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('completing recurring task creates next task once', () async {
    final actions = container.read(taskActionsProvider.notifier);
    final now = DateTime.now();
    final dueAt = DateTime(now.year, now.month, now.day + 2, now.hour);
    final source = await actions.createTask(
      Task(
        id: '',
        userId: 'user-1',
        title: '背单词',
        courseName: '学习',
        dueAt: dueAt,
        recurrenceRule: TaskRecurrenceRule.daily(),
        checklistItems: const [
          TaskChecklistItem(
            id: 'step-1',
            title: '复习旧词',
            isCompleted: true,
          ),
          TaskChecklistItem(id: 'step-2', title: '学习新词'),
        ],
      ),
      reminderLeadMinutes: const [],
    );

    await actions.setComplete(source, true);
    await actions.setComplete(source, true);

    final tasks = await container.read(taskRepositoryProvider).getAll();
    final nextTasks = tasks
        .where((task) => task.recurrenceSourceTaskId == source.id)
        .toList();

    expect(tasks, hasLength(2));
    expect(nextTasks, hasLength(1));
    expect(nextTasks.single.title, '背单词');
    expect(nextTasks.single.isCompleted, isFalse);
    expect(nextTasks.single.dueAt, dueAt.add(const Duration(days: 1)));
    expect(nextTasks.single.recurrenceRule?.label, '每天');
    expect(
      nextTasks.single.checklistItems.map((item) => item.title),
      ['复习旧词', '学习新词'],
    );
    expect(
      nextTasks.single.checklistItems.every((item) => !item.isCompleted),
      isTrue,
    );
  });
}
