import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:allflow/data/sync/sync_engine.dart';

class SyncScheduler {
  SyncScheduler(this._engine);
  final SyncEngine _engine;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _periodicTimer;
  bool _isOnline = false;

  void start() {
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final wasOnline = _isOnline;
      _isOnline = results.any((r) => r != ConnectivityResult.none);
      if (!wasOnline && _isOnline) {
        // Network recovered: push pending ops immediately
        _engine.push();
      }
    });

    // Periodic sync every 5 minutes
    _periodicTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => _engine.push(),
    );

    // Initial push
    _engine.push();
  }

  void stop() {
    _connectivitySub?.cancel();
    _periodicTimer?.cancel();
    _connectivitySub = null;
    _periodicTimer = null;
  }

  Future<void> syncNow() => _engine.push();

  Future<void> pullNow({DateTime? since}) =>
      _engine.pullFromRemote(since: since);
}
