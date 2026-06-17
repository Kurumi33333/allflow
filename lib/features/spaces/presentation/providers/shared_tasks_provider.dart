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

final _sharedTasksBySpaceStreamProvider =
    StreamProvider.family<List<SharedTask>, String>((ref, spaceId) {
  final repo = ref.watch(sharedTaskRepositoryProvider);
  return repo.watchVisibleBySpace(
    spaceId: spaceId,
    userId: _currentSharedTaskUserId(),
  );
});

final sharedTasksBySpaceProvider =
    Provider.family<AsyncValue<List<SharedTask>>, String>((ref, spaceId) {
  final scoped = ref.watch(_sharedTasksBySpaceStreamProvider(spaceId));
  if (scoped.hasValue) return scoped;
  final global = ref.watch(sharedTasksProvider);
  if (global.hasValue) {
    return AsyncValue.data(
      global.value!
          .where((task) => task.spaceId == spaceId)
          .toList(growable: false),
    );
  }
  return scoped;
});

final _ignoredSharedTasksBySpaceStreamProvider =
    StreamProvider.family<List<SharedTask>, String>((ref, spaceId) {
  final repo = ref.watch(sharedTaskRepositoryProvider);
  return repo.watchIgnoredBySpace(
    spaceId: spaceId,
    userId: _currentSharedTaskUserId(),
  );
});

final ignoredSharedTasksBySpaceProvider =
    Provider.family<AsyncValue<List<SharedTask>>, String>((ref, spaceId) {
  final scoped = ref.watch(_ignoredSharedTasksBySpaceStreamProvider(spaceId));
  if (scoped.hasValue) return scoped;
  final global = ref.watch(ignoredSharedTasksProvider);
  if (global.hasValue) {
    return AsyncValue.data(
      global.value!
          .where((task) => task.spaceId == spaceId)
          .toList(growable: false),
    );
  }
  return scoped;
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
    return created;
  }

  Future<void> ignoreTask(String id) async {
    final userId = _currentUserId();
    final repo = ref.read(sharedTaskRepositoryProvider);
    final current = state.value ?? [];
    final matches = current.where((item) => item.id == id).toList();
    if (matches.isEmpty) return;
    await repo.ignoreTask(matches.first, userId: userId);
    ref.invalidate(ignoredSharedTasksProvider);
    ref.invalidate(ignoredSharedTasksBySpaceProvider(matches.first.spaceId));
  }

  Future<void> restoreIgnoredTask(SharedTask task) async {
    final userId = _currentUserId();
    final repo = ref.read(sharedTaskRepositoryProvider);
    await repo.restoreIgnoredTask(task, userId: userId);
    ref.invalidate(ignoredSharedTasksProvider);
    ref.invalidate(ignoredSharedTasksBySpaceProvider(task.spaceId));
  }

  Future<SharedTask> addSharedTask(SharedTask task) async {
    final repo = ref.read(sharedTaskRepositoryProvider);
    final created = await repo.create(task, userId: _currentUserId());
    return created;
  }

  Future<SharedTask> updateSharedTask(SharedTask task) async {
    final repo = ref.read(sharedTaskRepositoryProvider);
    final updated = await repo.update(task, userId: _currentUserId());
    ref.invalidate(sharedTaskCanManageProvider(task));
    ref.invalidate(sharedTasksBySpaceProvider(task.spaceId));
    return updated;
  }

  Future<void> deleteSharedTask(SharedTask task) async {
    final repo = ref.read(sharedTaskRepositoryProvider);
    await repo.softDelete(task, userId: _currentUserId());
    ref.invalidate(ignoredSharedTasksProvider);
    ref.invalidate(sharedTasksBySpaceProvider(task.spaceId));
    ref.invalidate(ignoredSharedTasksBySpaceProvider(task.spaceId));
  }
}
