import 'package:allflow/models/task.dart';

class TodayTaskBuckets {
  const TodayTaskBuckets({
    required this.overdue,
    required this.upcoming,
    required this.completed,
    required this.todayPendingCount,
  });

  final List<Task> overdue;
  final List<Task> upcoming;
  final List<Task> completed;
  final int todayPendingCount;

  int get pendingCount => overdue.length + upcoming.length;
}

TodayTaskBuckets partitionTodayTasks(List<Task> tasks, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final overdue = <Task>[];
  final upcoming = <Task>[];
  final completed = <Task>[];
  var todayPendingCount = 0;

  for (final task in tasks) {
    if (task.isCompleted) {
      completed.add(task);
      continue;
    }
    final dueDay = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);
    if (dueDay.isBefore(today)) {
      overdue.add(task);
    } else {
      upcoming.add(task);
      if (dueDay == today) {
        todayPendingCount++;
      }
    }
  }

  upcoming.sort((a, b) {
    final dueCompare = a.dueAt.compareTo(b.dueAt);
    if (dueCompare != 0) return dueCompare;
    return a.createdAt.compareTo(b.createdAt);
  });

  return TodayTaskBuckets(
    overdue: overdue,
    upcoming: upcoming,
    completed: completed,
    todayPendingCount: todayPendingCount,
  );
}
