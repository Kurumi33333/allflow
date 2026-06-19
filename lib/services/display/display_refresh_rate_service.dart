import 'package:flutter/services.dart';

class DisplayRefreshRateSnapshot {
  const DisplayRefreshRateSnapshot({
    required this.currentRefreshRate,
    required this.preferredRefreshRate,
    required this.highestRefreshRate,
  });

  final double currentRefreshRate;
  final double preferredRefreshRate;
  final double highestRefreshRate;

  factory DisplayRefreshRateSnapshot.fromMap(Map<dynamic, dynamic> value) {
    return DisplayRefreshRateSnapshot(
      currentRefreshRate: _readDouble(value, 'currentRefreshRate'),
      preferredRefreshRate: _readDouble(value, 'preferredRefreshRate'),
      highestRefreshRate: _readDouble(value, 'highestRefreshRate'),
    );
  }

  static double _readDouble(Map<dynamic, dynamic> value, String key) {
    final raw = value[key];
    return raw is num ? raw.toDouble() : 0;
  }
}

class DisplayRefreshRateService {
  const DisplayRefreshRateService._();

  static const _channel = MethodChannel('allflow/display_refresh_rate');

  static Future<bool> setHighRefreshRateEnabled(bool enabled) async {
    try {
      final applied = await _channel.invokeMethod<bool>(
        'setHighRefreshRateEnabled',
        {'enabled': enabled},
      );
      return applied ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<DisplayRefreshRateSnapshot?> getRefreshRateSnapshot() async {
    try {
      final snapshot = await _channel.invokeMapMethod<dynamic, dynamic>(
        'getRefreshRateSnapshot',
      );
      if (snapshot == null) return null;
      return DisplayRefreshRateSnapshot.fromMap(snapshot);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
