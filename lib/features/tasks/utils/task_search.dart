import 'package:allflow/models/task.dart';

List<Task> searchTasks(List<Task> tasks, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return const [];
  return tasks
      .where(
        (task) => [
          task.title,
          task.courseName,
          task.note ?? '',
          task.sourceText ?? '',
        ].any((field) => field.toLowerCase().contains(normalized)),
      )
      .toList();
}
