import 'dart:async';
import 'package:allflow/core/config/supabase_config.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:allflow/data/sync/sync_engine.dart';
import 'package:allflow/data/sync/sync_log.dart';

typedef InternetAccessChecker = Future<bool> Function();

class SyncScheduler {
  SyncScheduler(
    this._engine, {
    Connectivity? connectivity,
    InternetAccessChecker? hasInternetAccess,
  })  : _connectivity = connectivity ?? Connectivity(),
        _hasInternetAccess = hasInternetAccess ?? _supabaseReachable;

  final SyncEngine _engine;
  final Connectivity _connectivity;
  final InternetAccessChecker _hasInternetAccess;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _periodicTimer;
  bool _isOnline = false;
  bool _hasConnectivitySnapshot = false;

  void start() {
    SyncLog.info('scheduler start');
    _connectivitySub = _connectivity.onConnectivityChanged.listen((results) {
      AppLog.fireAndReport(
        _handleConnectivityChanged(results),
        module: 'sync',
        operation: 'connectivity check failed',
      );
    });

    // Periodic sync every 5 minutes
    _periodicTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) {
        AppLog.fireAndReport(
          _pushIfReachable('periodic trigger'),
          module: 'sync',
          operation: 'periodic push failed',
        );
      },
    );
  }

  Future<void> _handleConnectivityChanged(
    List<ConnectivityResult> results,
  ) async {
    final hadUsableInternet = _isOnline;
    final hasNetworkLink = results.any((r) => r != ConnectivityResult.none);
    _isOnline = hasNetworkLink && await _safeHasInternetAccess();
    SyncLog.info(
      'connectivity changed: online=$_isOnline '
      'link=$hasNetworkLink raw=${results.map((e) => e.name).join(",")}',
    );
    if (!_hasConnectivitySnapshot) {
      _hasConnectivitySnapshot = true;
      return;
    }
    if (!hadUsableInternet && _isOnline) {
      await _pushIfReachable('network recovered');
    }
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
    return _pushIfReachable('manual trigger');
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

  Future<void> _pushIfReachable(String reason) async {
    if (!await _safeHasInternetAccess()) {
      SyncLog.info('$reason skipped: internet unreachable');
      return;
    }
    SyncLog.info('$reason: push');
    await _engine.pushIfNeeded();
  }

  Future<bool> _safeHasInternetAccess() async {
    try {
      return await _hasInternetAccess();
    } catch (error, stackTrace) {
      SyncLog.error('internet reachability check failed', error, stackTrace);
      return false;
    }
  }

  static final InternetConnection _supabaseConnection =
      InternetConnection.createInstance(
    useDefaultOptions: false,
    customCheckOptions: [
      InternetCheckOption(
        uri: Uri.parse('${SupabaseConfig.url}/rest/v1/'),
        responseStatusFn: (response) => response.statusCode < 500,
      ),
    ],
  );

  static Future<bool> _supabaseReachable() {
    return _supabaseConnection.hasInternetAccess;
  }
}
