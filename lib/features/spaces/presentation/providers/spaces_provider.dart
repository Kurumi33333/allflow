import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/data/mock_data.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/features/spaces/data/space_repository.dart';

final spaceRepositoryProvider = Provider<SpaceRepository>((ref) {
  return SpaceRepository(ref.watch(appDatabaseProvider));
});

final spacesProvider =
    AsyncNotifierProvider<SpacesNotifier, List<Space>>(
  SpacesNotifier.new,
);

class SpacesNotifier extends AsyncNotifier<List<Space>> {
  @override
  Future<List<Space>> build() async {
    // Phase 2: mock fallback. Phase 6: swap to repository.
    return List<Space>.from(mockSpaces);
  }
}
