import 'package:allflow/models/task.dart';

typedef TaskRescheduleUndoEntry = ({
  Task originalTask,
  DateTime movedDueAt,
});

class TaskRescheduleUndoResult {
  const TaskRescheduleUndoResult({
    required this.restoredCount,
    required this.failedCount,
  });

  final int restoredCount;
  final int failedCount;
}

List<TaskRescheduleUndoEntry> taskRescheduleUndoEntries({
  required Iterable<Task> originalTasks,
  required Map<String, DateTime> targetDueAtByTaskId,
  required Iterable<Task> currentTasks,
}) {
  final currentTasksById = {for (final task in currentTasks) task.id: task};
  final entries = <TaskRescheduleUndoEntry>[];
  for (final originalTask in originalTasks) {
    final movedDueAt = targetDueAtByTaskId[originalTask.id];
    if (movedDueAt != null &&
        currentTasksById[originalTask.id]?.dueAt == movedDueAt) {
      entries.add(
        (originalTask: originalTask, movedDueAt: movedDueAt),
      );
    }
  }
  return entries;
}

Future<TaskRescheduleUndoResult> undoTaskReschedules({
  required Iterable<TaskRescheduleUndoEntry> entries,
  required Task? Function(String taskId) currentTaskForId,
  required Future<void> Function(Task task, DateTime dueAt) rescheduleTask,
}) async {
  var restoredCount = 0;
  var failedCount = 0;

  for (final entry in entries) {
    final originalTask = entry.originalTask;
    final currentTask = currentTaskForId(originalTask.id);
    if (currentTask == null ||
        currentTask.isCompleted ||
        currentTask.dueAt != entry.movedDueAt) {
      failedCount++;
      continue;
    }

    try {
      await rescheduleTask(currentTask, originalTask.dueAt);
    } catch (_) {
      // Verify current state because the local save may have succeeded.
    }

    if (currentTaskForId(originalTask.id)?.dueAt == originalTask.dueAt) {
      restoredCount++;
    } else {
      failedCount++;
    }
  }

  return TaskRescheduleUndoResult(
    restoredCount: restoredCount,
    failedCount: failedCount,
  );
}
