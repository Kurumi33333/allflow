import 'dart:async';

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

String _currentSharedTaskUserId() {
  try {
    return Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
  } catch (_) {
    return 'local_user';
  }
}

final sharedTasksProvider =
    AsyncNotifierProvider<SharedTasksNotifier, List<SharedTask>>(
  SharedTasksNotifier.new,
);

final ignoredSharedTasksProvider = StreamProvider<List<SharedTask>>((ref) {
  final repo = ref.watch(sharedTaskRepositoryProvider);
  return repo.watchIgnored(userId: _currentSharedTaskUserId());
});

final sharedTaskCanManageProvider =
    FutureProvider.family<bool, SharedTask>((ref, task) {
  final repo = ref.watch(sharedTaskRepositoryProvider);
  return repo.canManage(task: task, userId: _currentSharedTaskUserId());
});

class SharedTasksNotifier extends AsyncNotifier<List<SharedTask>> {
  StreamSubscription<List<SharedTask>>? _watchSub;

  @override
  Future<List<SharedTask>> build() async {
    final repo = ref.watch(sharedTaskRepositoryProvider);
    _watchSub?.cancel();
    _watchSub = repo.watchVisible(userId: _currentUserId()).listen((tasks) {
      state = AsyncValue.data(tasks);
    });
    ref.onDispose(() {
      _watchSub?.cancel();
      _watchSub = null;
    });
    return repo.getVisible(userId: _currentUserId());
  }

  String _currentUserId() => _currentSharedTaskUserId();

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
    ref.invalidate(ignoredSharedTasksProvider);
  }

  Future<void> restoreIgnoredTask(SharedTask task) async {
    final userId = _currentUserId();
    final repo = ref.read(sharedTaskRepositoryProvider);
    await repo.restoreIgnoredTask(task, userId: userId);
    final current = state.value ?? [];
    if (current.every((item) => item.id != task.id)) {
      state = AsyncValue.data([task, ...current]);
    }
    ref.invalidate(ignoredSharedTasksProvider);
  }

  Future<SharedTask> addSharedTask(SharedTask task) async {
    final repo = ref.read(sharedTaskRepositoryProvider);
    final created = await repo.create(task, userId: _currentUserId());
    final current = state.value ?? [];
    state = AsyncValue.data([created, ...current]);
    return created;
  }

  Future<SharedTask> updateSharedTask(SharedTask task) async {
    final repo = ref.read(sharedTaskRepositoryProvider);
    final updated = await repo.update(task, userId: _currentUserId());
    final current = state.value ?? [];
    state = AsyncValue.data([
      for (final item in current)
        if (item.id == updated.id) updated else item,
    ]);
    ref.invalidate(sharedTaskCanManageProvider(task));
    return updated;
  }

  Future<void> deleteSharedTask(SharedTask task) async {
    final repo = ref.read(sharedTaskRepositoryProvider);
    await repo.softDelete(task, userId: _currentUserId());
    final current = state.value ?? [];
    state = AsyncValue.data([
      for (final item in current)
        if (item.id != task.id) item,
    ]);
    ref.invalidate(ignoredSharedTasksProvider);
  }
}
