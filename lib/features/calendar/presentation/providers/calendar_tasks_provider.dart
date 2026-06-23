import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final calendarTaskCountsProvider =
    Provider.autoDispose<Map<DateTime, int>>((ref) {
  final tasks = ref.watch(todayTasksProvider).value ?? const <Task>[];
  final counts = <DateTime, int>{};
  for (final task in tasks) {
    final day = _normalizeDate(task.dueAt);
    counts.update(day, (value) => value + 1, ifAbsent: () => 1);
  }
  return counts;
});

final selectedDateTasksProvider =
    Provider.autoDispose.family<List<Task>, DateTime>((ref, selectedDate) {
  final tasks = ref.watch(todayTasksProvider).value ?? const <Task>[];
  final selectedDay = _normalizeDate(selectedDate);
  return [
    for (final task in tasks)
      if (_normalizeDate(task.dueAt).isAtSameMomentAs(selectedDay)) task,
  ];
});

final calendarPageDataProvider = Provider.autoDispose
    .family<AsyncValue<CalendarPageData>, DateTime>((ref, selectedDate) {
  final selectedDay = _normalizeDate(selectedDate);
  return ref.watch(todayTasksProvider).whenData((tasks) {
    final counts = <DateTime, int>{};
    final selectedTasks = <Task>[];
    for (final task in tasks) {
      final day = _normalizeDate(task.dueAt);
      counts.update(day, (value) => value + 1, ifAbsent: () => 1);
      if (day.isAtSameMomentAs(selectedDay)) {
        selectedTasks.add(task);
      }
    }
    return CalendarPageData(
      tasks: tasks,
      selectedTasks: selectedTasks,
      taskCounts: counts,
    );
  });
});

class CalendarPageData {
  const CalendarPageData({
    required this.tasks,
    required this.selectedTasks,
    required this.taskCounts,
  });

  final List<Task> tasks;
  final List<Task> selectedTasks;
  final Map<DateTime, int> taskCounts;
}

DateTime _normalizeDate(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}
