import 'package:allflow/models/task.dart';
import 'package:allflow/shared/utils/search_text_matcher.dart';

List<Task> searchTasks(List<Task> tasks, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return const [];
  return tasks
      .where(
        (task) => [
          task.title,
          task.courseName,
          task.note,
          task.sourceText,
        ].any((field) =>
            field == null ? false : matchSearchText(field, normalized).matches),
      )
      .toList();
}
