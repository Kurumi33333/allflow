import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final taskRefreshCoordinatorProvider = Provider<TaskRefreshCoordinator>((ref) {
  return TaskRefreshCoordinator(ref);
});

class TaskRefreshCoordinator {
  const TaskRefreshCoordinator(this._ref);

  final Ref _ref;

  void refreshTasks() {
    _ref.invalidate(todayTasksProvider);
  }
}
