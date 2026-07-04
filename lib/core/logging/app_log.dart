import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';

abstract final class AppLog {
  const AppLog._();

  static final Talker talker = Talker(
    settings: TalkerSettings(useConsoleLogs: false),
  );

  static void info(String module, String message) {
    if (!kDebugMode) return;
    talker.info('[allflow][$module] $message');
  }

  static void error(
    String module,
    String message,
    Object error, [
    StackTrace? stackTrace,
  ]) {
    if (!kDebugMode) return;
    talker.handle(error, stackTrace, '[allflow][$module] $message');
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
