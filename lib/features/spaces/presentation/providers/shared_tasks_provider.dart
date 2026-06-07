import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/features/spaces/data/shared_task_repository.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';

final sharedTaskRepositoryProvider = Provider<SharedTaskRepository>((ref) {
  return SharedTaskRepository(ref.watch(appDatabaseProvider));
});

final sharedTasksProvider =
    AsyncNotifierProvider<SharedTasksNotifier, List<SharedTask>>(
  SharedTasksNotifier.new,
);

class SharedTasksNotifier extends AsyncNotifier<List<SharedTask>> {
  @override
  Future<List<SharedTask>> build() async {
    final repo = ref.watch(sharedTaskRepositoryProvider);
    return repo.getVisible(userId: _currentUserId());
  }

  String _currentUserId() {
    try {
      return Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
    } catch (_) {
      return 'local_user';
    }
  }

  Future<Task> pullTask(SharedTask task) async {
    final userId = _currentUserId();
    final repo = ref.read(sharedTaskRepositoryProvider);
    final created = await repo.pullToTodo(task, userId: userId);
    await ref.read(todayTasksProvider.notifier).addLoadedTask(created);
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((t) => t.id != task.id).toList());
    return created;
  }

  Future<void> ignoreTask(String id) async {
    final userId = _currentUserId();
    final repo = ref.read(sharedTaskRepositoryProvider);
    final current = state.value ?? [];
    final matches = current.where((item) => item.id == id).toList();
    if (matches.isEmpty) return;
    await repo.ignoreTask(matches.first, userId: userId);
    state = AsyncValue.data(current.where((t) => t.id != id).toList());
  }

  Future<void> addSharedTask(SharedTask task) async {
    final repo = ref.read(sharedTaskRepositoryProvider);
    final created = await repo.create(task, userId: _currentUserId());
    final current = state.value ?? [];
    state = AsyncValue.data([created, ...current]);
  }
}
