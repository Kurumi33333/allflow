import 'dart:async';

import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/data/sync/shared_space_realtime_sync.dart';
import 'package:allflow/data/sync/sync_cursor_store.dart';
import 'package:allflow/data/sync/sync_engine.dart';
import 'package:allflow/data/sync/sync_log.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/data/sync/sync_scheduler.dart';
import 'package:allflow/features/notifications/presentation/providers/notification_task_action_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final syncEngineProvider = Provider<SyncEngine>(
  (ref) {
    final db = ref.watch(appDatabaseProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    final engine = SyncEngine(
      db: db,
      supabase: Supabase.instance.client,
      sharedPreferences: prefs,
    );
    ref.onDispose(engine.dispose);
    return engine;
  },
  dependencies: [sharedPreferencesProvider],
);

final syncStatusProvider = StreamProvider<SyncRuntimeStatus>(
  (ref) {
    final engine = ref.watch(syncEngineProvider);
    final controller = StreamController<SyncRuntimeStatus>.broadcast();

    void emit() => controller.add(engine.runtimeStatus.value);

    emit();
    engine.runtimeStatus.addListener(emit);
    ref.onDispose(() {
      engine.runtimeStatus.removeListener(emit);
      controller.close();
    });
    return controller.stream;
  },
  dependencies: [syncEngineProvider],
);

final syncSchedulerProvider = Provider<SyncScheduler>(
  (ref) {
    final engine = ref.watch(syncEngineProvider);
    SyncLog.info('syncSchedulerProvider init');
    final scheduler = SyncScheduler(engine);
    scheduler.start();
    ref.onDispose(() {
      SyncLog.info('syncSchedulerProvider dispose');
      scheduler.stop();
    });
    return scheduler;
  },
  dependencies: [syncEngineProvider],
);

bool _isForeground(AppLifecycleState? state) =>
    state != AppLifecycleState.paused &&
    state != AppLifecycleState.hidden &&
    state != AppLifecycleState.detached;

class _ForegroundObserver with WidgetsBindingObserver {
  _ForegroundObserver(this.onChanged);

  final void Function(bool foreground) onChanged;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // inactive（通知中心、多任务切换）仍算前台，避免频繁重订阅。
    onChanged(_isForeground(state));
  }
}

/// Near-real-time shared-space updates: Realtime events trigger a debounced
/// normal pull while signed in and in the foreground.
final sharedSpaceRealtimeProvider = Provider<void>(
  (ref) {
    final scheduler = ref.watch(syncSchedulerProvider);
    final auth = Supabase.instance.client.auth;
    final realtime = SharedSpaceRealtimeSync(
      source: SupabaseSharedSpaceEventSource(Supabase.instance.client),
      requestSync: scheduler.pullNow,
    );
    final observer = _ForegroundObserver(realtime.setForeground);
    WidgetsBinding.instance.addObserver(observer);
    realtime
        .setForeground(_isForeground(WidgetsBinding.instance.lifecycleState));
    realtime.setSignedIn(auth.currentUser != null);
    final sub = auth.onAuthStateChange.listen(
      (state) => realtime.setSignedIn(state.session != null),
    );
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(observer);
      sub.cancel();
      realtime.dispose();
    });
  },
  dependencies: [syncSchedulerProvider],
);

final syncBootstrapProvider = Provider<void>(
  (ref) {
    SyncLog.info('syncBootstrapProvider init');
    ref.watch(sharedSpaceRealtimeProvider);
    final scheduler = ref.watch(syncSchedulerProvider);
    final cursorStore = SyncCursorStore(ref.watch(sharedPreferencesProvider));

    Future<void> runSyncForUser(String userId) async {
      final engine = ref.read(syncEngineProvider);
      await runSyncBootstrapSequence(
        userId: userId,
        hasCursor: cursorStore.hasAnyCursorForUser(userId),
        repairUnsyncedSpaces: engine.repairUnsyncedSpaces,
        pushPending: scheduler.syncNow,
        pullRemote: ({DateTime? since}) => scheduler.pullNow(since: since),
        reconcileLocalReminders: () => ref
            .read(notificationTaskActionProvider)
            .synchronizeLocalReminders(),
      );
    }

    // 记录最近触发过 fullSync 的 user id，避免 tokenRefreshed/userUpdated 等
    // 同用户重复事件再次触发全量同步。
    String? lastSyncedUserId;

    final currentUser = Supabase.instance.client.auth.currentUser;
    SyncLog.info('bootstrap current user: ${currentUser?.id ?? "null"}');
    if (currentUser != null) {
      SyncLog.info('bootstrap trigger pull+push');
      lastSyncedUserId = currentUser.id;
      AppLog.fireAndReport(
        runSyncForUser(currentUser.id),
        module: 'sync',
        operation: 'bootstrap sync failed',
      );
    }

    final sub =
        Supabase.instance.client.auth.onAuthStateChange.listen((authState) {
      final event = authState.event;
      final userId = authState.session?.user.id;
      SyncLog.info(
        'auth state changed: event=${event.name} user=${userId ?? "null"}',
      );

      // 登出：清空水位线，不触发同步。
      if (event == AuthChangeEvent.signedOut || userId == null) {
        lastSyncedUserId = null;
        return;
      }

      // 仅在「真正登录」或「切换用户」时触发 fullSync。
      // tokenRefreshed / userUpdated / passwordRecovery / mfaChallengeVerified
      // 都不应该重跑全量。
      final isLoginEvent = event == AuthChangeEvent.signedIn ||
          event == AuthChangeEvent.initialSession;
      final isUserSwitch = userId != lastSyncedUserId;

      if (isLoginEvent && isUserSwitch) {
        SyncLog.info('auth trigger pull+push: event=${event.name}');
        lastSyncedUserId = userId;
        AppLog.fireAndReport(
          runSyncForUser(userId),
          module: 'sync',
          operation: 'auth sync failed',
        );
      } else {
        SyncLog.info(
          'auth event ignored: event=${event.name} sameUser=${!isUserSwitch}',
        );
      }
    });
    ref.onDispose(() {
      SyncLog.info('syncBootstrapProvider dispose');
      sub.cancel();
    });
  },
  dependencies: [
    sharedPreferencesProvider,
    syncEngineProvider,
    syncSchedulerProvider,
    sharedSpaceRealtimeProvider,
  ],
);

Future<void> runSyncBootstrapSequence({
  required String userId,
  required bool hasCursor,
  required Future<void> Function() repairUnsyncedSpaces,
  required Future<void> Function() pushPending,
  required Future<void> Function({DateTime? since}) pullRemote,
  required Future<void> Function() reconcileLocalReminders,
}) async {
  SyncLog.info('bootstrap sequence: user=$userId hasCursor=$hasCursor');
  await repairUnsyncedSpaces();
  await pushPending();
  if (hasCursor) {
    await pullRemote();
  } else {
    await pullRemote(since: DateTime.fromMillisecondsSinceEpoch(0));
  }
  await reconcileLocalReminders();
  await pushPending();
}
