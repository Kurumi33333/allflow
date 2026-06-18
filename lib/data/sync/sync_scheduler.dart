import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:allflow/data/sync/sync_engine.dart';
import 'package:allflow/data/sync/sync_log.dart';

class SyncScheduler {
  SyncScheduler(this._engine);
  final SyncEngine _engine;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _periodicTimer;
  bool _isOnline = false;
  bool _hasConnectivitySnapshot = false;

  void start() {
    SyncLog.info('scheduler start');
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final wasOnline = _isOnline;
      _isOnline = results.any((r) => r != ConnectivityResult.none);
      SyncLog.info(
        'connectivity changed: online=$_isOnline raw=${results.map((e) => e.name).join(",")}',
      );
      if (!_hasConnectivitySnapshot) {
        _hasConnectivitySnapshot = true;
        return;
      }
      if (!wasOnline && _isOnline) {
        // Network recovered: push pending ops immediately
        SyncLog.info('network recovered: trigger push');
        _engine.pushIfNeeded();
      }
    });

    // Periodic sync every 5 minutes
    _periodicTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) {
        SyncLog.info('periodic trigger: push');
        _engine.pushIfNeeded();
      },
    );
  }

  void stop() {
    SyncLog.info('scheduler stop');
    _connectivitySub?.cancel();
    _periodicTimer?.cancel();
    _connectivitySub = null;
    _periodicTimer = null;
    _hasConnectivitySnapshot = false;
    _isOnline = false;
  }

  Future<void> syncNow() {
    SyncLog.info('manual trigger: push');
    return _engine.pushIfNeeded();
  }

  Future<void> pullNow({DateTime? since}) {
    SyncLog.info(
      'manual trigger: pull since=${since?.toIso8601String() ?? "default"}',
    );
    return _engine.pullFromRemote(since: since);
  }

  Future<void> clearQueue() {
    SyncLog.info('manual trigger: clear queue');
    return _engine.clearQueue();
  }
}
