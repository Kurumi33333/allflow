import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/data/mock_data.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(ref.watch(appDatabaseProvider));
});

final todayTasksProvider =
    AsyncNotifierProvider<TodayTasksNotifier, List<Task>>(
  TodayTasksNotifier.new,
);

class TodayTasksNotifier extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() async {
    // Phase 2: mock fallback. Phase 6: swap to repository.
    // final repo = ref.watch(taskRepositoryProvider);
    // return repo.getAll();
    return List<Task>.from(mockTasks);
  }

  Future<void> addTask(Task task) async {
    final current = state.value ?? [];
    state = AsyncValue.data([...current, task]);
  }

  Future<void> toggleComplete(Task task) async {
    final current = state.value ?? [];
    state = AsyncValue.data([
      for (final t in current)
        if (t.id == task.id)
          Task(
            id: t.id,
            userId: t.userId,
            title: t.title,
            dueAt: t.dueAt,
            courseId: t.courseId,
            courseName: t.courseName,
            isImportant: t.isImportant,
            isCompleted: !t.isCompleted,
            status: t.isCompleted ? TaskStatus.pending : TaskStatus.completed,
            completedAt: t.isCompleted ? null : DateTime.now(),
            note: t.note,
            sourceId: t.sourceId,
            sourceText: t.sourceText,
            sharedTaskId: t.sharedTaskId,
            spaceId: t.spaceId,
            createdAt: t.createdAt,
            updatedAt: DateTime.now(),
          )
        else
          t,
    ]);
  }

  Future<void> removeTask(String id) async {
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((t) => t.id != id).toList());
  }
}
