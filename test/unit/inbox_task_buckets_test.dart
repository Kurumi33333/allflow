import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

Task _task({
  required String id,
  required DateTime dueAt,
  bool isCompleted = false,
}) {
  return Task(
    id: id,
    userId: 'u1',
    title: id,
    dueAt: dueAt,
    isCompleted: isCompleted,
    createdAt: DateTime(2026, 5, 25, 9, 0),
    updatedAt: DateTime(2026, 5, 25, 9, 0),
  );
}

void main() {
  test('pending includes all incomplete tasks, sorted by dueAt', () {
    final now = DateTime(2026, 5, 25, 12, 0);
    final tasks = <Task>[
      _task(id: 'future', dueAt: DateTime(2026, 5, 27, 18, 0)),
      _task(id: 'overdue', dueAt: DateTime(2026, 5, 23, 10, 0)),
      _task(id: 'today-evening', dueAt: DateTime(2026, 5, 25, 18, 0)),
    ];

    final buckets = partitionInboxTasks(tasks, now);
    final titles = buckets.pending.map((t) => t.title).toList();

    expect(titles, ['overdue', 'today-evening', 'future']);
    expect(buckets.todayPendingCount, 1);
    expect(buckets.overduePendingCount, 1);
  });

  test('pending groups are ordered by time bucket with lightweight labels', () {
    final now = DateTime(2026, 5, 25, 12, 0);
    final tasks = <Task>[
      _task(id: 'later', dueAt: DateTime(2026, 5, 28, 18, 0)),
      _task(id: 'tomorrow', dueAt: DateTime(2026, 5, 26, 8, 0)),
      _task(id: 'today', dueAt: DateTime(2026, 5, 25, 18, 0)),
      _task(id: 'overdue', dueAt: DateTime(2026, 5, 23, 10, 0)),
    ];

    final groups = partitionInboxTasks(tasks, now).pendingGroups;

    expect(
      groups.map((group) => group.bucket).toList(),
      [
        PendingTimeBucket.overdue,
        PendingTimeBucket.today,
        PendingTimeBucket.tomorrow,
        PendingTimeBucket.later,
      ],
    );
    expect(groups.map((group) => group.label).toList(), [
      '逾期',
      '今天',
      '明天',
      '之后',
    ]);
    expect(groups.map((group) => group.tasks.single.id).toList(), [
      'overdue',
      'today',
      'tomorrow',
      'later',
    ]);
  });

  test('completed tasks go to completed bucket regardless of date', () {
    final now = DateTime(2026, 5, 25, 12, 0);
    final tasks = <Task>[
      _task(id: 'done', dueAt: DateTime(2026, 5, 25, 10, 0), isCompleted: true),
      _task(id: 'pending', dueAt: DateTime(2026, 5, 25, 18, 0)),
    ];

    final buckets = partitionInboxTasks(tasks, now);

    expect(buckets.pending.length, 1);
    expect(buckets.completed.length, 1);
    expect(buckets.completed.first.id, 'done');
  });
}
