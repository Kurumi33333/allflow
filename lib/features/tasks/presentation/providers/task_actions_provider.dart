import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';

final taskActionsProvider =
    NotifierProvider<TaskActionsNotifier, void>(TaskActionsNotifier.new);

class TaskActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> createTask(Task task) async {
    await ref.read(todayTasksProvider.notifier).addTask(task);
  }

  Future<void> toggleComplete(Task task) async {
    await ref.read(todayTasksProvider.notifier).toggleComplete(task);
  }

  Future<void> deleteTask(String id) async {
    await ref.read(todayTasksProvider.notifier).removeTask(id);
  }

  Future<void> updateTask(Task task) async {
    await ref.read(todayTasksProvider.notifier).updateTask(task);
  }

  Future<void> toggleImportant(Task task) async {
    await ref.read(todayTasksProvider.notifier).toggleImportant(task);
  }
}
