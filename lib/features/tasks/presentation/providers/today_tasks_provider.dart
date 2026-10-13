import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/task.dart';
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
  StreamSubscription<List<Task>>? _watchSub;

  @override
  Future<List<Task>> build() async {
    final repo = ref.watch(taskRepositoryProvider);
    _watchSub?.cancel();
    final initial = Completer<List<Task>>();
    _watchSub = repo.watchAll().listen(
      (tasks) {
        if (!initial.isCompleted) {
          initial.complete(tasks);
          return;
        }
        _publishIfChanged(tasks);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!initial.isCompleted) {
          initial.completeError(error, stackTrace);
          return;
        }
        state = AsyncValue.error(error, stackTrace);
      },
    );
    ref.onDispose(() {
      _watchSub?.cancel();
      _watchSub = null;
    });
    return initial.future;
  }

  void _publishIfChanged(List<Task> tasks) {
    final current = state.value;
    if (_sameSnapshot(current, tasks)) return;
    state = AsyncValue.data(tasks);
  }

  bool _sameSnapshot(List<Task>? current, List<Task> next) {
    if (current == null || current.length != next.length) return false;
    for (var index = 0; index < current.length; index++) {
      final before = current[index];
      final after = next[index];
      if (before.id != after.id || before.updatedAt != after.updatedAt) {
        return false;
      }
    }
    return true;
  }

  Future<Task> addTask(Task task) async {
    final repo = ref.read(taskRepositoryProvider);
    final created = await repo.create(task);
    final current = state.value ?? [];
    // watchAll() 流可能在 await 期间已把 created 推入 state，
    // 不去重会导致同一 id 在列表中出现两次（Column ValueKey 撞）。
    if (current.any((t) => t.id == created.id)) return created;
    state = AsyncValue.data([...current, created]);
    return created;
  }

  Future<void> addLoadedTask(Task task) async {
    final current = state.value ?? [];
    if (current.any((t) => t.id == task.id)) return;
    state = AsyncValue.data([...current, task]);
  }

  Future<void> toggleComplete(Task task) async {
    final updated = Task(
      id: task.id,
      userId: task.userId,
      title: task.title,
      dueAt: task.dueAt,
      courseId: task.courseId,
      courseName: task.courseName,
      isImportant: task.isImportant,
      isCompleted: !task.isCompleted,
      status: task.isCompleted ? TaskStatus.pending : TaskStatus.completed,
      completedAt: task.isCompleted ? null : DateTime.now(),
      note: task.note,
      sourceId: task.sourceId,
      sourceText: task.sourceText,
      sharedTaskId: task.sharedTaskId,
      spaceId: task.spaceId,
      recurrenceRule: task.recurrenceRule,
      recurrenceSourceTaskId: task.recurrenceSourceTaskId,
      checklistItems: task.checklistItems,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );
    await updateTask(updated);
  }

  Future<Task> updateTask(Task task) async {
    final repo = ref.read(taskRepositoryProvider);
    final updated = await repo.update(task);
    final current = state.value ?? [];
    state = AsyncValue.data([
      for (final t in current)
        if (t.id == updated.id) updated else t,
    ]);
    return updated;
  }

  Future<void> toggleImportant(Task task) async {
    final updated = Task(
      id: task.id,
      userId: task.userId,
      title: task.title,
      dueAt: task.dueAt,
      courseId: task.courseId,
      courseName: task.courseName,
      isImportant: !task.isImportant,
      isCompleted: task.isCompleted,
      status: task.status,
      completedAt: task.completedAt,
      note: task.note,
      sourceId: task.sourceId,
      sourceText: task.sourceText,
      sharedTaskId: task.sharedTaskId,
      spaceId: task.spaceId,
      recurrenceRule: task.recurrenceRule,
      recurrenceSourceTaskId: task.recurrenceSourceTaskId,
      checklistItems: task.checklistItems,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );
    await updateTask(updated);
  }

  Future<void> removeTask(String id) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.softDelete(id);
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((t) => t.id != id).toList());
  }
}
