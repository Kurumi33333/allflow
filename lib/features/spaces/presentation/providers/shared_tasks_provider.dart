import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/data/mock_data.dart';

final sharedTasksProvider =
    AsyncNotifierProvider<SharedTasksNotifier, List<SharedTask>>(
  SharedTasksNotifier.new,
);

class SharedTasksNotifier extends AsyncNotifier<List<SharedTask>> {
  @override
  Future<List<SharedTask>> build() async {
    // Phase 2: mock fallback. Phase 6: swap to repository.
    return List<SharedTask>.from(mockSharedTasks);
  }

  void pullTask(SharedTask task) {
    final current = state.value ?? [];
    state = AsyncValue.data([
      for (final t in current)
        if (t.id == task.id)
          SharedTask(
            id: t.id,
            title: t.title,
            spaceId: t.spaceId,
            spaceName: t.spaceName,
            dueAt: t.dueAt,
            isImportant: t.isImportant,
            pulledCount: t.pulledCount + 1,
            createdBy: t.createdBy,
            postedBy: t.postedBy,
            createdAt: t.createdAt,
            updatedAt: DateTime.now(),
          )
        else
          t,
    ]);
  }

  void ignoreTask(String id) {
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((t) => t.id != id).toList());
  }
}
