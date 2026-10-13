import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/space_task_stats.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final spaceTaskStatsProvider =
    StreamProvider.autoDispose<Map<String, SpaceTaskStats>>((ref) {
  return ref.watch(taskRepositoryProvider).watchSpaceTaskStats();
});
