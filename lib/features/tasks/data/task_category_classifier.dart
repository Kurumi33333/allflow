import 'package:allflow/data/remote/supabase_task_client.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/models/task.dart';

abstract class TaskCategoryClassifier {
  Future<TaskCategory> classify(Task task);
}

class AiTaskCategoryClassifier implements TaskCategoryClassifier {
  AiTaskCategoryClassifier(this._remoteClient);

  final SupabaseRemoteClient _remoteClient;

  @override
  Future<TaskCategory> classify(Task task) async {
    final json = await _remoteClient.callAiClassifyTask(
      title: task.title,
      note: task.note,
      sourceText: task.sourceText,
      dueAtIso: task.dueAt.toIso8601String(),
    );
    return TaskCategoryPresets.resolveAiCategory(
      categoryKey: json['category_key'] as String?,
      categoryName: json['category_name'] as String?,
      legacyCourseName: json['course_name'] as String?,
      confidence: (json['category_confidence'] as num?)?.toDouble(),
    );
  }
}
