import 'package:flutter/services.dart';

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
}
