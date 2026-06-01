import 'package:flutter/foundation.dart';

abstract final class SyncLog {
  const SyncLog._();

  static void info(String message) {
    if (!kDebugMode) return;
    debugPrint('[SYNC] $message');
  }

  static void error(String message, Object error, [StackTrace? stackTrace]) {
    if (!kDebugMode) return;
    debugPrint('[SYNC][ERROR] $message | $error');
    if (stackTrace != null) {
      debugPrint('[SYNC][STACK] $stackTrace');
    }
  }
}
