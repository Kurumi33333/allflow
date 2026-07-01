import 'dart:async';

import 'package:flutter/foundation.dart';

abstract final class AppLog {
  const AppLog._();

  static void info(String module, String message) {
    if (!kDebugMode) return;
    debugPrint('[allflow][$module] $message');
  }

  static void error(
    String module,
    String message,
    Object error, [
    StackTrace? stackTrace,
  ]) {
    if (!kDebugMode) return;
    debugPrint('[allflow][$module][error] $message | $error');
    if (stackTrace != null) {
      debugPrint('[allflow][$module][stack] $stackTrace');
    }
  }

  static void fireAndReport(
    Future<void> future, {
    required String module,
    required String operation,
  }) {
    unawaited(
      future.catchError((Object error, StackTrace stackTrace) {
        AppLog.error(module, operation, error, stackTrace);
      }),
    );
  }
}
