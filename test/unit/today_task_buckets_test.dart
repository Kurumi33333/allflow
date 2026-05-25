import 'package:allflow/features/home/presentation/widgets/today_task_buckets.dart';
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
  test('upcoming tasks are sorted by dueAt ascending', () {
    final now = DateTime(2026, 5, 25, 12, 0);
    final tasks = <Task>[
      _task(id: 'pm', dueAt: DateTime(2026, 5, 27, 18, 0)),
      _task(id: 'am', dueAt: DateTime(2026, 5, 27, 6, 0)),
      _task(id: 'today-evening', dueAt: DateTime(2026, 5, 25, 18, 0)),
    ];

    final buckets = partitionTodayTasks(tasks, now);
    final titles = buckets.upcoming.map((t) => t.title).toList();

    expect(titles, ['today-evening', 'am', 'pm']);
  });
}
