import 'package:allflow/models/task.dart';

DateTime todayLocalDay(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

bool isSameTodayLocalDay(DateTime a, DateTime b) {
  return todayLocalDay(a) == todayLocalDay(b);
}

void sortCompletedTasksByLatestAction(List<Task> tasks) {
  tasks.sort((a, b) {
    final aRank = a.completedAt ?? a.updatedAt;
    final bRank = b.completedAt ?? b.updatedAt;
    return bRank.compareTo(aRank);
  });
}

int completedTodayCount(List<Task> tasks, DateTime now) {
  return tasks.where((task) {
    final markTime = task.completedAt ?? task.updatedAt;
    return isSameTodayLocalDay(markTime, now);
  }).length;
}
