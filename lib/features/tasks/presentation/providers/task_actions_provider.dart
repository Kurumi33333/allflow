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
    final updatedTask = Task(
      id: task.id,
      userId: task.userId,
      title: task.title,
      dueAt: task.dueAt,
      courseId: task.courseId,
      courseName: task.courseName,
      isImportant: task.isImportant,
      isCompleted: isCompleted,
      status: isCompleted ? TaskStatus.completed : TaskStatus.pending,
      completedAt: isCompleted ? DateTime.now() : null,
      note: task.note,
      sourceId: task.sourceId,
      sourceText: task.sourceText,
      sharedTaskId: task.sharedTaskId,
      spaceId: task.spaceId,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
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
    final updatedTask = Task(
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
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );
    await ref.read(todayTasksProvider.notifier).updateTask(updatedTask);
    await NotificationScheduler.instance.rebuildForTask(updatedTask);
  }
}
