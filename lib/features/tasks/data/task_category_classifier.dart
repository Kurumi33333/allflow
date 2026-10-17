import 'package:allflow/data/remote/supabase_task_client.dart';
import 'package:allflow/features/tasks/data/personal_category_rule_store.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/domain/task_category_rule_matcher.dart';
import 'package:allflow/models/task.dart';

abstract class TaskCategoryClassifier {
  Future<TaskCategory> classify(Task task);
}

typedef TaskCategoryJsonLoader = Future<Map<String, dynamic>> Function({
  required String title,
  String? note,
  String? sourceText,
  String? dueAtIso,
});

class AiTaskCategoryClassifier implements TaskCategoryClassifier {
  AiTaskCategoryClassifier(
    SupabaseRemoteClient remoteClient, {
    TaskCategoryRuleMatcher? ruleMatcher,
    PersonalCategoryRuleStore? personalRules,
  }) : this.withRemoteLoader(
          remoteClient.callAiClassifyTask,
          ruleMatcher: ruleMatcher,
          personalRules: personalRules,
        );

  AiTaskCategoryClassifier.withRemoteLoader(
    this._loadRemoteCategory, {
    TaskCategoryRuleMatcher? ruleMatcher,
    PersonalCategoryRuleStore? personalRules,
  })  : _personalRules = personalRules,
        _ruleMatcher = ruleMatcher ?? const TaskCategoryRuleMatcher();

  final TaskCategoryJsonLoader _loadRemoteCategory;
  final TaskCategoryRuleMatcher _ruleMatcher;
  final PersonalCategoryRuleStore? _personalRules;

  @override
  Future<TaskCategory> classify(Task task) async {
    final personal =
        TaskCategoryPresets.byKey(_personalRules?.match(task.title));
    if (personal != null) return personal;

    final localCategory = _ruleMatcher.matchTask(task);
    if (localCategory != null) return localCategory;

    final json = await _loadRemoteCategory(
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
