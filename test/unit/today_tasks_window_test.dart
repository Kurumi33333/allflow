import 'package:allflow/core/mappers/task_mapper.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final base = DateTime(2026, 6, 10, 9);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.taskDao.upsertAll([
      for (var i = 0; i < 2; i++)
        taskToCompanion(Task(
          id: 'p$i',
          userId: 'u',
          title: 'pending $i',
          dueAt: base,
          createdAt: base,
          updatedAt: base,
        )),
      for (var i = 0; i < 12; i++)
        taskToCompanion(Task(
          id: 'c$i',
          userId: 'u',
          title: i == 3 ? 'special' : 'done $i',
          dueAt: base,
          isCompleted: true,
          status: TaskStatus.completed,
          completedAt: base.add(Duration(hours: i)),
          createdAt: base,
          updatedAt: base,
        )),
    ]);
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<List<String>> ids() async =>
      [for (final t in await container.read(todayTasksProvider.future)) t.id];

  test('loads pending tasks and one page of the newest completed ones',
      () async {
    final loaded = await ids();

    expect(loaded.where((id) => id.startsWith('p')), hasLength(2));
    expect(loaded.where((id) => id.startsWith('c')).toSet(),
        {'c11', 'c10', 'c9', 'c8', 'c7'});
    expect(await container.read(completedTaskCountProvider.future), 12);
  });

  test('growing the window loads more completed tasks', () async {
    await ids();
    container.read(inboxCompletedWindowProvider.notifier).state =
        (limit: 10, searchQuery: '');

    expect((await ids()).where((id) => id.startsWith('c')), hasLength(10));
  });

  test('search window finds completed tasks beyond the loaded page', () async {
    await ids();
    container.read(inboxCompletedWindowProvider.notifier).state =
        (limit: null, searchQuery: 'spec');

    final loaded = await ids();
    expect(loaded.where((id) => id.startsWith('c')), ['c3']);
    expect(loaded.where((id) => id.startsWith('p')), hasLength(2));
  });
}
