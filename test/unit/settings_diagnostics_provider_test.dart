import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/data/local/app_database.dart' as local;
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/settings/presentation/providers/notification_diagnostics_provider.dart';
import 'package:allflow/features/settings/presentation/providers/sync_diagnostics_provider.dart';
import 'package:allflow/models/reminder.dart';
import 'package:allflow/services/notifications/notification_action_diagnostics.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('notification diagnostics reports local future reminder summary', () {
    final firstReminderAt = DateTime(2026, 6, 29, 10);
    final diagnostics = buildNotificationDiagnostics(
      notificationsEnabled: true,
      exactAlarmPermissionGranted: false,
      systemPendingCount: 2,
      lastAction: NotificationActionDiagnostic(
        actionId: 'complete_task',
        outcome: '完成成功',
        handledAt: DateTime(2026, 6, 29, 12),
        taskId: 'task-1',
      ),
      reminders: [
        Reminder(
          id: 'reminder-late',
          taskId: 'task-1',
          userId: 'user-1',
          remindAt: DateTime(2026, 6, 29, 11),
          reminderType: ReminderType.overdue,
          notificationId: 102,
        ),
        Reminder(
          id: 'reminder-first',
          taskId: 'task-2',
          userId: 'user-1',
          remindAt: firstReminderAt,
          reminderType: ReminderType.custom,
          notificationId: 101,
        ),
      ],
    );

    expect(diagnostics.notificationsEnabled, isTrue);
    expect(diagnostics.systemPendingCount, 2);
    expect(diagnostics.localFutureReminderCount, 2);
    expect(diagnostics.scheduleModeLabel, 'unavailable');
    expect(diagnostics.exactAlarmRequired, isTrue);
    expect(diagnostics.exactAlarmPermissionGranted, isFalse);
    expect(diagnostics.exactAlarmReady, isFalse);
    expect(diagnostics.lastActionId, 'complete_task');
    expect(diagnostics.lastActionOutcome, '完成成功');
    expect(diagnostics.lastActionTaskId, 'task-1');
    expect(diagnostics.nextReminderAt, firstReminderAt);
    expect(diagnostics.nextNotificationId, 101);
  });

  test('notification diagnostics reports required exact alarm permission state',
      () {
    final exact = buildNotificationDiagnostics(
      notificationsEnabled: true,
      exactAlarmPermissionGranted: true,
      systemPendingCount: 1,
      reminders: const [],
    );
    final missingPermission = buildNotificationDiagnostics(
      notificationsEnabled: true,
      exactAlarmPermissionGranted: false,
      systemPendingCount: 1,
      reminders: const [],
    );

    expect(exact.scheduleModeLabel, 'exactAllowWhileIdle');
    expect(exact.exactAlarmRequired, isFalse);
    expect(exact.exactAlarmReady, isTrue);
    expect(missingPermission.scheduleModeLabel, 'unavailable');
    expect(missingPermission.exactAlarmRequired, isTrue);
    expect(missingPermission.exactAlarmReady, isFalse);
  });

  test('sync diagnostics counts recent operations by status', () {
    final lastFailureAt = DateTime(2026, 6, 29, 12);
    final lastSuccessAt = DateTime(2026, 6, 29, 11);
    final diagnostics = buildSyncDiagnostics(
      status: const SyncRuntimeStatus(
        phase: SyncPhase.pushing,
        completed: 1,
        total: 3,
      ),
      recent: [
        _syncOperation(
          id: 'pending',
          status: 'pending',
          updatedAt: DateTime(2026, 6, 29, 10),
        ),
        _syncOperation(
          id: 'success',
          status: 'success',
          updatedAt: lastSuccessAt,
        ),
        _syncOperation(
          id: 'failed-new',
          status: 'failed',
          updatedAt: lastFailureAt,
          lastError: 'network timeout',
        ),
        _syncOperation(
          id: 'failed-old',
          status: 'failed',
          updatedAt: DateTime(2026, 6, 29, 9),
          lastError: 'older error',
        ),
      ],
    );

    expect(diagnostics.runtimeStatus.phase, SyncPhase.pushing);
    expect(diagnostics.runtimeStatus.progress, closeTo(1 / 3, 0.001));
    expect(diagnostics.pendingCount, 1);
    expect(diagnostics.failedCount, 2);
    expect(diagnostics.lastFailureAt, lastFailureAt);
    expect(diagnostics.lastSuccessAt, lastSuccessAt);
    expect(diagnostics.lastError, 'network timeout');
    expect(diagnostics.hasOutstanding, isTrue);
  });

  test('sync diagnostics counts the full outstanding queue', () {
    final lastFailureAt = DateTime(2026, 6, 29, 12);
    final lastSuccessAt = DateTime(2026, 6, 29, 11);
    final diagnostics = buildSyncDiagnostics(
      status: const SyncRuntimeStatus.idle(),
      recent: [
        _syncOperation(
          id: 'success',
          status: 'success',
          updatedAt: lastSuccessAt,
        ),
      ],
      outstanding: [
        _syncOperation(
          id: 'pending-old',
          status: 'pending',
          updatedAt: DateTime(2026, 6, 29, 8),
        ),
        _syncOperation(
          id: 'failed',
          status: 'failed',
          updatedAt: lastFailureAt,
          lastError: 'remote rejected',
        ),
        _syncOperation(
          id: 'pending-new',
          status: 'pending',
          updatedAt: DateTime(2026, 6, 29, 10),
        ),
      ],
    );

    expect(diagnostics.pendingCount, 2);
    expect(diagnostics.failedCount, 1);
    expect(diagnostics.lastSuccessAt, lastSuccessAt);
    expect(diagnostics.lastFailureAt, lastFailureAt);
    expect(diagnostics.lastError, 'remote rejected');
  });

  test('sync diagnostics provider supports overridden runtime status',
      () async {
    final db = local.AppDatabase.forTesting(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        syncStatusProvider.overrideWith(
          (ref) => Stream.value(const SyncRuntimeStatus.idle()),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(db.close);
    final subscription = container.listen(
      syncDiagnosticsProvider,
      (_, __) {},
    );
    addTearDown(subscription.close);

    final diagnostics = await container.read(syncDiagnosticsProvider.future);

    expect(diagnostics.runtimeStatus.phase, SyncPhase.idle);
  });
}

local.SyncOperation _syncOperation({
  required String id,
  required String status,
  required DateTime updatedAt,
  String? lastError,
}) {
  return local.SyncOperation(
    id: id,
    entityType: 'task',
    entityId: 'task-$id',
    operation: 'update',
    payloadJson: '{}',
    status: status,
    retryCount: 0,
    lastError: lastError,
    createdAt: updatedAt,
    updatedAt: updatedAt,
  );
}
