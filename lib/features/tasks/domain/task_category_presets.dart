import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/models/task.dart';

abstract final class TaskCategoryPresets {
  static const minTrustedAiConfidence = 0.5;
  static const allKey = 'all';
  static const fallbackKey = 'other';

  static const all = <TaskCategory>[
    TaskCategory(key: 'study', name: '学习'),
    TaskCategory(key: 'work', name: '工作'),
    TaskCategory(key: 'life', name: '生活'),
    TaskCategory(key: 'health', name: '健康'),
    TaskCategory(key: 'shopping', name: '购物'),
    TaskCategory(key: 'travel', name: '出行'),
    TaskCategory(key: 'finance', name: '财务'),
    TaskCategory(key: fallbackKey, name: '其他'),
  ];

  static TaskCategory get fallback => all.last;

  static TaskCategory? byKey(String? key) {
    final normalized = _normalizeKey(key);
    if (normalized == null) return null;
    for (final category in all) {
      if (category.key == normalized) return category;
    }
    return null;
  }

  static TaskCategory? byName(String? name) {
    final normalized = _normalizeName(name);
    if (normalized == null) return null;
    for (final category in all) {
      if (_normalizeName(category.name) == normalized) return category;
    }
    return null;
  }

  static TaskCategory resolveAiCategory({
    required String? categoryKey,
    required String? categoryName,
    required String? legacyCourseName,
    required double? confidence,
  }) {
    if (confidence != null && confidence < minTrustedAiConfidence) {
      return fallback;
    }
    return byKey(categoryKey) ??
        byName(categoryName) ??
        byName(legacyCourseName) ??
        fallback;
  }

  static TaskCategory categoryForTask(Task task) {
    return byName(task.courseName) ?? fallback;
  }

  static String? _normalizeKey(String? key) {
    final value = key?.trim().toLowerCase();
    if (value == null || value.isEmpty) return null;
    return value;
  }

  static String? _normalizeName(String? name) {
    final value = name?.replaceAll(RegExp(r'\s+'), '').trim();
    if (value == null || value.isEmpty) return null;
    return value;
  }
}

List<Task> filterTasksByCategory(List<Task> tasks, String? categoryKey) {
  if (categoryKey == null || categoryKey == TaskCategoryPresets.allKey) {
    return tasks;
  }
  final category = TaskCategoryPresets.byKey(categoryKey);
  if (category == null) return tasks;
  return tasks
      .where(
        (task) => TaskCategoryPresets.categoryForTask(task).key == category.key,
      )
      .toList(growable: false);
}
