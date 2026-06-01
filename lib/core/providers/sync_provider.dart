import 'dart:async';

import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/data/sync/sync_engine.dart';
import 'package:allflow/data/sync/sync_log.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/data/sync/sync_scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final engine = SyncEngine(
    db: db,
    supabase: Supabase.instance.client,
  );
  ref.onDispose(engine.dispose);
  return engine;
});

final syncStatusProvider = StreamProvider<SyncRuntimeStatus>((ref) {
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
});

final syncSchedulerProvider = Provider<SyncScheduler>((ref) {
  final engine = ref.watch(syncEngineProvider);
  SyncLog.info('syncSchedulerProvider init');
  final scheduler = SyncScheduler(engine);
  scheduler.start();
  ref.onDispose(() {
    SyncLog.info('syncSchedulerProvider dispose');
    scheduler.stop();
  });
  return scheduler;
});

final syncBootstrapProvider = Provider<void>((ref) {
  SyncLog.info('syncBootstrapProvider init');
  final scheduler = ref.watch(syncSchedulerProvider);
  Future<void> runFullSync() async {
    await scheduler.pullNow(since: DateTime.fromMillisecondsSinceEpoch(0));
    await scheduler.syncNow();
  }

  final currentUser = Supabase.instance.client.auth.currentUser;
  SyncLog.info('bootstrap current user: ${currentUser?.id ?? "null"}');
  if (currentUser != null) {
    SyncLog.info('bootstrap trigger pull+push');
    unawaited(runFullSync());
  }

  final sub =
      Supabase.instance.client.auth.onAuthStateChange.listen((authState) {
    SyncLog.info(
      'auth state changed: event=${authState.event.name} user=${authState.session?.user.id ?? "null"}',
    );
    if (authState.session?.user != null) {
      SyncLog.info('auth trigger pull+push');
      unawaited(runFullSync());
    }
  });
  ref.onDispose(() {
    SyncLog.info('syncBootstrapProvider dispose');
    sub.cancel();
  });
});
