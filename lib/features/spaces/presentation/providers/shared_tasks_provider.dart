import 'dart:async';

import 'package:allflow/core/logging/app_log.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/features/spaces/data/shared_task_repository.dart';
import 'package:allflow/models/shared_task_update_event.dart';
import 'package:allflow/models/space_recent_activity.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';

final sharedTaskRepositoryProvider = Provider<SharedTaskRepository>((ref) {
  return SharedTaskRepository(ref.watch(appDatabaseProvider));
});

final sharedTaskPullSyncProvider = Provider<Future<void> Function()>((ref) {
  return () => ref.read(syncSchedulerProvider).syncNow();
});

final sharedTasksProvider =
    AsyncNotifierProvider<SharedTasksNotifier, List<SharedTask>>(
  SharedTasksNotifier.new,
);

final myPendingSharedTasksProvider = Provider<List<SharedTask>>((ref) {
  final tasks = ref.watch(sharedTasksProvider).valueOrNull ?? const [];
  final userId = currentUserIdOrLocal();
  return tasks
      .where(
        (task) =>
            task.status != SharedTaskStatus.completed &&
            (task.assigneeId == null || task.assigneeId == userId),
      )
      .toList(growable: false);
});

final unclaimedSharedTasksProvider = Provider<List<SharedTask>>((ref) {
  return ref
      .watch(myPendingSharedTasksProvider)
      .where((task) => task.assigneeId == null)
      .toList(growable: false);
});

final sharedTasksAssignedToCurrentUserProvider = Provider<List<SharedTask>>(
  (ref) {
    final tasks = ref.watch(sharedTasksProvider).valueOrNull ?? const [];
    final userId = currentUserIdOrLocal();
    return tasks
        .where((task) => task.assigneeId == userId)
        .toList(growable: false);
  },
);

final myAssignedSharedTasksProvider = Provider<List<SharedTask>>((ref) {
  return ref
      .watch(sharedTasksAssignedToCurrentUserProvider)
      .where((task) => task.status != SharedTaskStatus.completed)
      .toList(growable: false);
});

final ignoredSharedTasksProvider =
    StreamProvider.autoDispose<List<SharedTask>>((ref) {
  final repo = ref.watch(sharedTaskRepositoryProvider);
  return repo.watchIgnored(userId: currentUserIdOrLocal());
});

final _sharedTasksBySpaceStreamProvider =
    StreamProvider.autoDispose.family<List<SharedTask>, String>((ref, spaceId) {
  final repo = ref.watch(sharedTaskRepositoryProvider);
  return repo.watchVisibleBySpace(
    spaceId: spaceId,
    userId: currentUserIdOrLocal(),
  );
});

final sharedTasksBySpaceProvider = Provider.autoDispose
    .family<AsyncValue<List<SharedTask>>, String>((ref, spaceId) {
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
    StreamProvider.autoDispose.family<List<SharedTask>, String>((ref, spaceId) {
  final repo = ref.watch(sharedTaskRepositoryProvider);
  return repo.watchIgnoredBySpace(
    spaceId: spaceId,
    userId: currentUserIdOrLocal(),
  );
});

final ignoredSharedTasksBySpaceProvider = Provider.autoDispose
    .family<AsyncValue<List<SharedTask>>, String>((ref, spaceId) {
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
    FutureProvider.autoDispose.family<bool, SharedTask>((ref, task) {
  final repo = ref.watch(sharedTaskRepositoryProvider);
  return repo.canManage(task: task, userId: currentUserIdOrLocal());
});

final sharedTaskCanPublishProvider =
    FutureProvider.autoDispose.family<bool, String>((ref, spaceId) {
  final repo = ref.watch(sharedTaskRepositoryProvider);
  return repo.canPublish(
    spaceId: spaceId,
    userId: currentUserIdOrLocal(),
  );
});

final sharedTaskActivityBySpaceProvider =
    StreamProvider.autoDispose.family<List<SharedTaskUpdateEvent>, String>(
  (ref, spaceId) {
    final repo = ref.watch(sharedTaskRepositoryProvider);
    return repo.watchActivityBySpace(spaceId);
  },
);

final recentSpaceActivityProvider =
    StreamProvider.autoDispose<List<SpaceRecentActivity>>((ref) {
  return ref.watch(sharedTaskRepositoryProvider).watchLatestActivityBySpace();
});

class SharedTasksNotifier extends AsyncNotifier<List<SharedTask>> {
  StreamSubscription<List<SharedTask>>? _watchSub;

  @override
  Future<List<SharedTask>> build() async {
    final repo = ref.watch(sharedTaskRepositoryProvider);
    _watchSub?.cancel();
    final initial = Completer<List<SharedTask>>();
    _watchSub = repo.watchVisible(userId: _currentUserId()).listen(
      (tasks) {
        if (!initial.isCompleted) {
          initial.complete(tasks);
          return;
        }
        _publishIfChanged(tasks);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!initial.isCompleted) {
          initial.completeError(error, stackTrace);
          return;
        }
        state = AsyncValue.error(error, stackTrace);
      },
    );
    ref.onDispose(() {
      _watchSub?.cancel();
      _watchSub = null;
    });
    return initial.future;
  }

  void _publishIfChanged(List<SharedTask> tasks) {
    final current = state.value;
    if (_sameSnapshot(current, tasks)) return;
    state = AsyncValue.data(tasks);
  }

  bool _sameSnapshot(List<SharedTask>? current, List<SharedTask> next) {
    if (current == null || current.length != next.length) return false;
    for (var index = 0; index < current.length; index++) {
      final before = current[index];
      final after = next[index];
      if (before.id != after.id ||
          before.updatedAt != after.updatedAt ||
          before.pulledCount != after.pulledCount ||
          before.assigneeId != after.assigneeId ||
          before.status != after.status) {
        return false;
      }
    }
    return true;
  }

  String _currentUserId() => currentUserIdOrLocal();

  Future<Task> pullTask(SharedTask task) async {
    final userId = _currentUserId();
    final repo = ref.read(sharedTaskRepositoryProvider);
    final created = await repo.pullToTodo(task, userId: userId);
    await ref.read(todayTasksProvider.notifier).addLoadedTask(created);
    AppLog.fireAndReport(
      ref.read(sharedTaskPullSyncProvider)(),
      module: 'shared-task',
      operation: 'pull sync failed',
    );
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

  Future<SharedTask> claimSharedTask(SharedTask task) async {
    final updated = await ref.read(sharedTaskRepositoryProvider).claimTask(
          task,
          userId: _currentUserId(),
        );
    ref.invalidate(sharedTasksBySpaceProvider(task.spaceId));
    return updated;
  }

  Future<SharedTask> updateAssignedTaskStatus(
    SharedTask task,
    SharedTaskStatus status,
  ) async {
    final updated =
        await ref.read(sharedTaskRepositoryProvider).updateAssignedTaskStatus(
              task,
              userId: _currentUserId(),
              status: status,
            );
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
