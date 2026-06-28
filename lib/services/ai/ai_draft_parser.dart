import 'package:allflow/features/tasks/domain/task_category_presets.dart';

class TaskDraft {
  TaskDraft({
    required this.title,
    this.dueAt,
    this.dueAtRaw,
    this.categoryKey,
    this.courseName,
    this.isImportant = false,
    this.note,
    required this.confidence,
  });

  final String title;
  final DateTime? dueAt;
  final String? dueAtRaw;
  final String? categoryKey;
  final String? courseName;
  final bool isImportant;
  final String? note;
  final DraftConfidence confidence;
}

class DraftConfidence {
  const DraftConfidence({
    this.title = 1.0,
    this.dueAt = 1.0,
    this.courseName = 1.0,
  });

  final double title;
  final double dueAt;
  final double courseName;

  String get label {
    final avg = (title + dueAt + courseName) / 3;
    if (avg >= 0.8) return 'high';
    if (avg >= 0.5) return 'medium';
    return 'low';
  }
}

class AiParseResult {
  AiParseResult({
    required this.tasks,
    required this.invalidTasks,
    required this.sourceSummary,
  });

  final List<TaskDraft> tasks;
  final List<InvalidTask> invalidTasks;
  final String sourceSummary;
}

class InvalidTask {
  const InvalidTask({required this.text, required this.reason});
  final String text;
  final String reason;
}

class AiDraftParser {
  static AiParseResult parseResponse(Map<String, dynamic> json) {
    final tasksJson = json['tasks'] as List<dynamic>? ?? [];
    final invalidJson = json['invalid_tasks'] as List<dynamic>? ?? [];
    final summary = json['source_summary'] as String? ?? '';

    final tasks = tasksJson.map((t) {
      final map = t as Map<String, dynamic>;
      final conf = map['confidence'] as Map<String, dynamic>? ?? {};
      final categoryConfidence = (map['category_confidence'] as num?)
              ?.toDouble() ??
          (conf['course_name'] as num?)?.toDouble();
      final category = TaskCategoryPresets.resolveAiCategory(
        categoryKey: map['category_key'] as String?,
        categoryName: map['category_name'] as String?,
        legacyCourseName: map['course_name'] as String?,
        confidence: categoryConfidence,
      );
      return TaskDraft(
        title: map['title'] as String? ?? '',
        dueAt: _parseDueAt(map['due_at']),
        dueAtRaw: map['due_at'] as String?,
        categoryKey: category.key,
        courseName: category.name,
        isImportant: map['is_important'] as bool? ?? false,
        note: map['note'] as String?,
        confidence: DraftConfidence(
          title: (conf['title'] as num?)?.toDouble() ?? 1.0,
          dueAt: (conf['due_at'] as num?)?.toDouble() ?? 1.0,
          courseName: categoryConfidence ?? 1.0,
        ),
      );
    }).toList();

    final invalid = invalidJson.map((t) {
      final map = t as Map<String, dynamic>;
      return InvalidTask(
        text: map['text'] as String? ?? '',
        reason: map['reason'] as String? ?? 'Unknown',
      );
    }).toList();

    return AiParseResult(
      tasks: tasks,
      invalidTasks: invalid,
      sourceSummary: summary,
    );
  }

  static DateTime? _parseDueAt(Object? value) {
    if (value is! String) return null;
    return DateTime.tryParse(value)?.toLocal();
  }
}
