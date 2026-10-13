import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pullTask triggers an immediate sync push for the pulled receipt',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    var pushCount = 0;
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sharedTaskPullSyncProvider.overrideWithValue(() async {
          pushCount += 1;
        }),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(db.close);

    final task = SharedTask(
      id: 'shared-pulled',
      title: '阅读论文',
      spaceId: 'space-1',
      dueAt: DateTime(2026, 6, 8, 18),
      createdBy: 'owner-1',
    );

    final personalTask =
        await container.read(sharedTasksProvider.notifier).pullTask(task);

    expect(personalTask.sharedTaskId, task.id);
    expect(pushCount, 1);
    final ops = await db.syncOperationDao.getPending();
    expect(
      ops.map((op) => op.entityType).toSet(),
      {'task', 'shared_task_receipt', 'shared_task_update_event'},
    );
  });

  test('bootstrap sync pushes local receipts before pulling remote tasks',
      () async {
    final calls = <String>[];

    await runSyncBootstrapSequence(
      userId: 'user-1',
      hasCursor: true,
      repairUnsyncedSpaces: () async => calls.add('repair'),
      pushPending: () async => calls.add('push'),
      pullRemote: ({DateTime? since}) async {
        calls.add(since == null ? 'pull-default' : 'pull-full');
      },
      reconcileLocalReminders: () async => calls.add('reconcile-reminders'),
    );

    expect(
      calls,
      ['repair', 'push', 'pull-default', 'reconcile-reminders', 'push'],
    );
  });

  test('first bootstrap still pushes pending receipts before full pull',
      () async {
    final calls = <String>[];

    await runSyncBootstrapSequence(
      userId: 'user-1',
      hasCursor: false,
      repairUnsyncedSpaces: () async => calls.add('repair'),
      pushPending: () async => calls.add('push'),
      pullRemote: ({DateTime? since}) async {
        expect(since, DateTime.fromMillisecondsSinceEpoch(0));
        calls.add('pull-full');
      },
      reconcileLocalReminders: () async => calls.add('reconcile-reminders'),
    );

    expect(
      calls,
      ['repair', 'push', 'pull-full', 'reconcile-reminders', 'push'],
    );
  });
}
