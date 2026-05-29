import 'package:allflow/models/task.dart';

class InboxTaskBuckets {
  const InboxTaskBuckets({
    required this.pending,
    required this.completed,
    required this.todayPendingCount,
    required this.overduePendingCount,
    required this.pendingGroups,
  });

  final List<Task> pending;
  final List<Task> completed;
  final int todayPendingCount;
  final int overduePendingCount;
  final List<PendingTimeGroup> pendingGroups;

  int get pendingCount => pending.length;
}

enum PendingTimeBucket { overdue, today, tomorrow, later }

class PendingTimeGroup {
  const PendingTimeGroup({
    required this.bucket,
    required this.label,
    required this.tasks,
  });

  final PendingTimeBucket bucket;
  final String label;
  final List<Task> tasks;
}

InboxTaskBuckets partitionInboxTasks(List<Task> tasks, DateTime now) {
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
    pending.add(task);
    if (dueDay.isAfter(today)) continue;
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

  final groups = _groupByTime(pending, today);

  return InboxTaskBuckets(
    pending: pending,
    completed: completed,
    todayPendingCount: todayPendingCount,
    overduePendingCount: overduePendingCount,
    pendingGroups: groups,
  );
}

List<PendingTimeGroup> _groupByTime(List<Task> sorted, DateTime today) {
  final tomorrow = today.add(const Duration(days: 1));
  final map = <PendingTimeBucket, List<Task>>{};

  for (final task in sorted) {
    final dueDay =
        DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);
    final bucket = dueDay.isBefore(today)
        ? PendingTimeBucket.overdue
        : dueDay == today
            ? PendingTimeBucket.today
            : dueDay == tomorrow
                ? PendingTimeBucket.tomorrow
                : PendingTimeBucket.later;
    (map[bucket] ??= []).add(task);
  }

  const labels = {
    PendingTimeBucket.overdue: '逾期',
    PendingTimeBucket.today: '今天',
    PendingTimeBucket.tomorrow: '明天',
    PendingTimeBucket.later: '之后',
  };

  return [
    for (final bucket in PendingTimeBucket.values)
      if (map[bucket]?.isNotEmpty == true)
        PendingTimeGroup(
          bucket: bucket,
          label: labels[bucket]!,
          tasks: map[bucket]!,
        ),
  ];
}
