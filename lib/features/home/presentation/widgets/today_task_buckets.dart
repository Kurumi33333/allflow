import 'package:allflow/models/task.dart';

class TodayTaskBuckets {
  const TodayTaskBuckets({
    required this.pending,
    required this.completed,
    required this.todayPendingCount,
    required this.overduePendingCount,
  });

  final List<Task> pending;
  final List<Task> completed;
  final int todayPendingCount;
  final int overduePendingCount;

  int get pendingCount => pending.length;
}

TodayTaskBuckets partitionTodayTasks(List<Task> tasks, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final pending = <Task>[];
  final completed = <Task>[];
  var todayPendingCount = 0;
  var overduePendingCount = 0;

  for (final task in tasks) {
    if (task.isCompleted) {
      completed.add(task);
      continue;
    }
    final dueDay = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);
    if (dueDay.isAfter(today)) continue;
    pending.add(task);
    if (dueDay == today) {
      todayPendingCount++;
    } else {
      overduePendingCount++;
    }
  }

  pending.sort((a, b) {
    final dueCompare = a.dueAt.compareTo(b.dueAt);
    if (dueCompare != 0) return dueCompare;
    return a.createdAt.compareTo(b.createdAt);
  });

  return TodayTaskBuckets(
    pending: pending,
    completed: completed,
    todayPendingCount: todayPendingCount,
    overduePendingCount: overduePendingCount,
  );
}
