import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/services/notifications/notification_scheduler.dart';

final taskActionsProvider =
    NotifierProvider<TaskActionsNotifier, void>(TaskActionsNotifier.new);

class TaskActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<Task> createTask(Task task) async {
    final created = await ref.read(todayTasksProvider.notifier).addTask(task);
    await NotificationScheduler.instance.rebuildForTask(created);
    return created;
  }

  Future<void> setComplete(Task task, bool isCompleted) async {
    final updatedTask = task.copyWith(
      isCompleted: isCompleted,
      status: isCompleted ? TaskStatus.completed : TaskStatus.pending,
      completedAt: isCompleted ? DateTime.now() : null,
    );
    await ref.read(todayTasksProvider.notifier).updateTask(updatedTask);
    await NotificationScheduler.instance.rebuildForTask(updatedTask);
  }

  Future<void> toggleComplete(Task task) async {
    await setComplete(task, !task.isCompleted);
  }

  Future<void> deleteTask(String id) async {
    await ref.read(todayTasksProvider.notifier).removeTask(id);
    await NotificationScheduler.instance.cancelForTask(id);
  }

  Future<void> updateTask(Task task) async {
    await ref.read(todayTasksProvider.notifier).updateTask(task);
    await NotificationScheduler.instance.rebuildForTask(task);
  }

  Future<void> toggleImportant(Task task) async {
    final updatedTask = task.copyWith(isImportant: !task.isImportant);
    await ref.read(todayTasksProvider.notifier).updateTask(updatedTask);
    await NotificationScheduler.instance.rebuildForTask(updatedTask);
  }
}
