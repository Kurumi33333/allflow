import 'dart:async';

import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/data/sync/sync_log.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Emits one event whenever shared-space data may have changed remotely.
/// Listening subscribes; cancelling the subscription unsubscribes.
abstract class SharedSpaceEventSource {
  Stream<void> events();
}

class SupabaseSharedSpaceEventSource implements SharedSpaceEventSource {
  SupabaseSharedSpaceEventSource(this._client);

  static const tables = [
    'spaces',
    'space_members',
    'shared_tasks',
    'shared_task_receipts',
    'shared_task_update_events',
  ];

  final SupabaseClient _client;

  @override
  Stream<void> events() {
    late final StreamController<void> controller;
    RealtimeChannel? channel;
    var hasSubscribed = false;

    controller = StreamController<void>(
      onListen: () {
        final ch = _client.channel('shared-space-changes');
        for (final table in tables) {
          ch.onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: table,
            callback: (_) => controller.add(null),
          );
        }
        channel = ch.subscribe((status, error) {
          if (status == RealtimeSubscribeStatus.subscribed) {
            // Re-subscribing after a drop may have missed events.
            if (hasSubscribed) controller.add(null);
            hasSubscribed = true;
          } else if (error != null) {
            SyncLog.error('shared space realtime status=${status.name}', error);
          }
        });
      },
      onCancel: () async {
        final ch = channel;
        if (ch != null) await _client.removeChannel(ch);
      },
    );
    return controller.stream;
  }
}

/// Turns realtime signals into debounced pulls while signed in and in the
/// foreground. Events are only signals; data still arrives via the sync pull.
class SharedSpaceRealtimeSync {
  SharedSpaceRealtimeSync({
    required SharedSpaceEventSource source,
    required Future<void> Function() requestSync,
    this.debounce = const Duration(milliseconds: 1500),
  })  : _source = source,
        _requestSync = requestSync;

  final SharedSpaceEventSource _source;
  final Future<void> Function() _requestSync;
  final Duration debounce;

  StreamSubscription<void>? _subscription;
  Timer? _timer;
  bool _signedIn = false;
  bool _foreground = true;

  bool get isSubscribed => _subscription != null;

  void setSignedIn(bool value) {
    if (_signedIn == value) return;
    _signedIn = value;
    _reconcile(requestOnStart: false);
  }

  void setForeground(bool value) {
    if (_foreground == value) return;
    _foreground = value;
    _reconcile(requestOnStart: true);
  }

  void dispose() {
    _signedIn = false;
    _reconcile(requestOnStart: false);
  }

  void _reconcile({required bool requestOnStart}) {
    final shouldRun = _signedIn && _foreground;
    if (!shouldRun) {
      _timer?.cancel();
      _timer = null;
      final sub = _subscription;
      _subscription = null;
      if (sub != null) {
        AppLog.fireAndReport(
          sub.cancel(),
          module: 'sync',
          operation: 'shared space realtime unsubscribe failed',
        );
      }
      return;
    }
    if (_subscription != null) return;
    _subscription = _source.events().listen(
          (_) => _schedule(),
          onError: (Object error, StackTrace stackTrace) => SyncLog.error(
            'shared space realtime stream error',
            error,
            stackTrace,
          ),
        );
    // Events may have been missed while backgrounded.
    if (requestOnStart) _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(debounce, () {
      _timer = null;
      AppLog.fireAndReport(
        _requestSync(),
        module: 'sync',
        operation: 'shared space realtime sync failed',
      );
    });
  }
}
