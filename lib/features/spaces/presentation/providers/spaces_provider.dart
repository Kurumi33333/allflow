import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/features/spaces/data/space_repository.dart';

final spaceRepositoryProvider = Provider<SpaceRepository>((ref) {
  return SpaceRepository(ref.watch(appDatabaseProvider));
});

final spacesProvider = AsyncNotifierProvider<SpacesNotifier, List<Space>>(
  SpacesNotifier.new,
);

class SpacesNotifier extends AsyncNotifier<List<Space>> {
  StreamSubscription<List<Space>>? _watchSub;

  @override
  Future<List<Space>> build() async {
    final repo = ref.watch(spaceRepositoryProvider);
    _watchSub?.cancel();
    _watchSub = repo.watchAll().listen((spaces) {
      state = AsyncValue.data(spaces);
    });
    ref.onDispose(() {
      _watchSub?.cancel();
      _watchSub = null;
    });
    return repo.getAll();
  }

  Future<void> addSpace(Space space) async {
    final repo = ref.read(spaceRepositoryProvider);
    final created = await repo.create(space);
    final current = state.value ?? [];
    if (current.any((item) => item.id == created.id)) return;
    state = AsyncValue.data([created, ...current]);
  }

  Future<void> saveJoinedSpace(Space space) async {
    final repo = ref.read(spaceRepositoryProvider);
    final saved = await repo.saveJoinedSpace(space);
    final current = state.value ?? [];
    final next = [
      saved,
      for (final item in current)
        if (item.id != saved.id) item,
    ];
    state = AsyncValue.data(next);
  }

  Future<void> removeSpace(String id) async {
    final repo = ref.read(spaceRepositoryProvider);
    await repo.softDelete(id);
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((space) => space.id != id).toList());
  }
}
