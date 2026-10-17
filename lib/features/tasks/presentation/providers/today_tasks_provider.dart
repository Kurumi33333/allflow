import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(ref.watch(appDatabaseProvider));
});

/// How many completed tasks [todayTasksProvider] keeps loaded: the newest
/// `limit` (all when null), narrowed to those matching `searchQuery`.
final inboxCompletedWindowProvider =
    StateProvider<({int? limit, String searchQuery})>(
  (ref) => (limit: InboxPageTokens.completedPageSize, searchQuery: ''),
);

/// Total number of completed tasks, independent of how many are loaded.
final completedTaskCountProvider = StreamProvider.autoDispose<int>((ref) {
  return ref.watch(taskRepositoryProvider).watchCompletedCount();
});

/// Tasks completed or created within `[from, to)`.
final activityTasksProvider = StreamProvider.autoDispose
    .family<List<Task>, (DateTime, DateTime)>((ref, range) {
  return ref
      .watch(taskRepositoryProvider)
      .watchActivityBetween(range.$1, range.$2);
});

/// Incomplete tasks plus a window of completed ones (see
/// [inboxCompletedWindowProvider]); not the full history.
final todayTasksProvider =
    AsyncNotifierProvider<TodayTasksNotifier, List<Task>>(
  TodayTasksNotifier.new,
);

class TodayTasksNotifier extends AsyncNotifier<List<Task>> {
  StreamSubscription<List<Task>>? _watchSub;

  @override
  Future<List<Task>> build() async {
    final repo = ref.watch(taskRepositoryProvider);
    final window = ref.watch(inboxCompletedWindowProvider);
    _watchSub?.cancel();
    final initial = Completer<List<Task>>();
    _watchSub = repo
        .watchInboxTasks(
      completedLimit: window.limit,
      searchQuery: window.searchQuery,
    )
        .listen(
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
    // watchInboxTasks() 流可能在 await 期间已把 created 推入 state，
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

  Future<Task?> completePendingTask(
    Task expected, {
    required DateTime completedAt,
  }) async {
    final updated = await ref.read(taskRepositoryProvider).completePending(
          expected,
          completedAt: completedAt,
        );
    if (updated != null) _replaceLoadedTask(updated);
    return updated;
  }

  Future<Task?> restoreCompletion({
    required Task completedTask,
    required Task originalTask,
  }) async {
    final restored = await ref.read(taskRepositoryProvider).restoreCompletion(
          completedTask: completedTask,
          originalTask: originalTask,
        );
    if (restored != null) _replaceLoadedTask(restored);
    return restored;
  }

  Future<Task?> reschedulePendingTask(
    Task expected,
    DateTime dueAt, {
    DateTime? updatedAt,
  }) async {
    final updated = await ref.read(taskRepositoryProvider).reschedulePending(
          expected,
          dueAt,
          updatedAt: updatedAt,
        );
    if (updated != null) _replaceLoadedTask(updated);
    return updated;
  }

  Future<PendingTaskDeletion?> softDeletePendingTask(Task expected) async {
    final deletion =
        await ref.read(taskRepositoryProvider).softDeletePending(expected);
    if (deletion != null) _removeLoadedTask(expected.id);
    return deletion;
  }

  Future<bool> softDeleteCreatedRecurringChild({
    required Task child,
    required String sourceTaskId,
  }) async {
    final deleted =
        await ref.read(taskRepositoryProvider).softDeleteCreatedRecurringChild(
              child: child,
              sourceTaskId: sourceTaskId,
            );
    if (deleted) _removeLoadedTask(child.id);
    return deleted;
  }

  void _replaceLoadedTask(Task updated) {
    final current = state.value ?? const <Task>[];
    if (!current.any((task) => task.id == updated.id)) return;
    state = AsyncValue.data([
      for (final task in current)
        if (task.id == updated.id) updated else task,
    ]);
  }

  void _removeLoadedTask(String id) {
    final current = state.value ?? const <Task>[];
    state = AsyncValue.data(current.where((task) => task.id != id).toList());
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
