import 'package:allflow/data/remote/supabase_task_client.dart';
import 'package:allflow/features/tasks/data/personal_category_rule_store.dart';
import 'package:allflow/features/tasks/data/task_category_classifier.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final taskCategoryClassifierProvider = Provider<TaskCategoryClassifier>((ref) {
  return AiTaskCategoryClassifier(
    SupabaseRemoteClient(Supabase.instance.client),
    personalRules: ref.watch(personalCategoryRuleStoreProvider),
  );
});

final taskCategoryAnalysisProvider =
    NotifierProvider<TaskCategoryAnalysisNotifier, Set<String>>(
  TaskCategoryAnalysisNotifier.new,
);

class TaskCategoryAnalysisNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  bool isAnalyzing(String taskId) => state.contains(taskId);

  Future<void> classifyIfNeeded(Task task) async {
    if (!_shouldClassify(task) || state.contains(task.id)) return;
    state = {...state, task.id};
    try {
      final category = await ref.read(taskCategoryClassifierProvider).classify(
            task,
          );
      final latest = await ref.read(taskRepositoryProvider).getById(task.id);
      if (latest == null || latest.deletedAt != null) return;
      if (_categoryChangedByUser(latest, task)) return;

      await ref.read(todayTasksProvider.notifier).updateTask(
            latest.copyWith(courseName: category.name),
          );
    } catch (_) {
      // Classification is opportunistic; task creation/editing must never fail.
    } finally {
      if (state.contains(task.id)) {
        state = {...state}..remove(task.id);
      }
    }
  }

  bool _shouldClassify(Task task) {
    if (task.isCollaborative) return false;
    if (task.title.trim().isEmpty) return false;
    return task.courseName.trim().isEmpty;
  }

  bool _categoryChangedByUser(Task latest, Task original) {
    final latestName = latest.courseName.trim();
    final originalName = original.courseName.trim();
    if (latestName == originalName) return false;
    return latestName.isNotEmpty &&
        TaskCategoryPresets.byName(latestName) != null;
  }
}
