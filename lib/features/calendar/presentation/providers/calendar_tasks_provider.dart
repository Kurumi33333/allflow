import 'package:allflow/core/providers/active_now_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef CalendarTaskWindow = ({DateTime from, DateTime to, String searchQuery});

/// The month around [date] (padded by a week for the grid's edge days), plus
/// tasks of any status matching [searchQuery].
CalendarTaskWindow calendarTaskWindowFor(DateTime date,
    [String searchQuery = '']) {
  return (
    from: DateTime(date.year, date.month, -6),
    to: DateTime(date.year, date.month + 1, 8),
    searchQuery: searchQuery,
  );
}

final calendarTaskWindowProvider =
    StateProvider.autoDispose<CalendarTaskWindow>(
  (ref) => calendarTaskWindowFor(DateTime.now()),
);

/// Incomplete tasks plus those inside [calendarTaskWindowProvider], not the
/// whole history.
final calendarTasksProvider = StreamProvider.autoDispose<List<Task>>((ref) {
  final window = ref.watch(calendarTaskWindowProvider);
  return ref.watch(taskRepositoryProvider).watchCalendarTasks(
        window.from,
        window.to,
        searchQuery: window.searchQuery,
      );
});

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
  final now = ref.watch(activeNowProvider).value ?? DateTime.now();
  final assignedSharedTasks =
      ref.watch(sharedTasksAssignedToCurrentUserProvider);
  final tasksAsync = ref.watch(calendarTasksProvider);
  // Keep showing the previous window's tasks while the next one loads.
  final tasks = tasksAsync.valueOrNull;
  if (tasks == null) {
    return tasksAsync.hasError
        ? AsyncValue.error(tasksAsync.error!, tasksAsync.stackTrace!)
        : const AsyncValue.loading();
  }
  final counts = <DateTime, int>{};
  final dayMarkers = <DateTime, CalendarDayTaskMarkers>{};
  final selectedTasks = <Task>[];
  final selectedSharedTasks = <SharedTask>[];
  final linkedSharedTaskIds = <String>{};
  for (final task in tasks) {
    final day = _normalizeDate(task.dueAt.toLocal());
    counts.update(day, (value) => value + 1, ifAbsent: () => 1);
    final markers = dayMarkers[day] ?? const CalendarDayTaskMarkers();
    dayMarkers[day] = markers.add(task, now);
    final sharedTaskId = task.sharedTaskId?.trim();
    if (sharedTaskId != null && sharedTaskId.isNotEmpty) {
      linkedSharedTaskIds.add(sharedTaskId);
    }
    if (day.isAtSameMomentAs(selectedDay)) {
      selectedTasks.add(task);
    }
  }
  final visibleSharedTasks = assignedSharedTasks
      .where((task) => !linkedSharedTaskIds.contains(task.id))
      .toList(growable: false);
  for (final task in visibleSharedTasks) {
    final day = _normalizeDate(task.dueAt.toLocal());
    counts.update(day, (value) => value + 1, ifAbsent: () => 1);
    final markers = dayMarkers[day] ?? const CalendarDayTaskMarkers();
    dayMarkers[day] = markers.addShared(task, now);
    if (day.isAtSameMomentAs(selectedDay)) {
      selectedSharedTasks.add(task);
    }
  }
  return AsyncValue.data(CalendarPageData(
    tasks: tasks,
    sharedTasks: visibleSharedTasks,
    selectedTasks: selectedTasks,
    selectedSharedTasks: selectedSharedTasks,
    taskCounts: counts,
    dayMarkers: dayMarkers,
  ));
});

class CalendarPageData {
  const CalendarPageData({
    required this.tasks,
    required this.sharedTasks,
    required this.selectedTasks,
    required this.selectedSharedTasks,
    required this.taskCounts,
    required this.dayMarkers,
  });

  final List<Task> tasks;
  final List<SharedTask> sharedTasks;
  final List<Task> selectedTasks;
  final List<SharedTask> selectedSharedTasks;
  final Map<DateTime, int> taskCounts;
  final Map<DateTime, CalendarDayTaskMarkers> dayMarkers;
}

class CalendarDayTaskMarkers {
  const CalendarDayTaskMarkers({
    this.pendingCount = 0,
    this.overdueCount = 0,
    this.completedCount = 0,
  });

  final int pendingCount;
  final int overdueCount;
  final int completedCount;

  int get totalCount => pendingCount + overdueCount + completedCount;

  CalendarDayTaskMarkers add(Task task, DateTime now) {
    return _add(task.dueAt, task.isCompleted, now);
  }

  CalendarDayTaskMarkers addShared(SharedTask task, DateTime now) {
    return _add(
      task.dueAt,
      task.status == SharedTaskStatus.completed,
      now,
    );
  }

  CalendarDayTaskMarkers _add(
    DateTime dueAt,
    bool isCompleted,
    DateTime now,
  ) {
    if (isCompleted) {
      return CalendarDayTaskMarkers(
        pendingCount: pendingCount,
        overdueCount: overdueCount,
        completedCount: completedCount + 1,
      );
    }
    if (dueAt.toLocal().isBefore(now)) {
      return CalendarDayTaskMarkers(
        pendingCount: pendingCount,
        overdueCount: overdueCount + 1,
        completedCount: completedCount,
      );
    }
    return CalendarDayTaskMarkers(
      pendingCount: pendingCount + 1,
      overdueCount: overdueCount,
      completedCount: completedCount,
    );
  }
}

DateTime _normalizeDate(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}
