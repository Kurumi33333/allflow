import 'package:allflow/core/logging/app_log.dart';

abstract final class SyncLog {
  const SyncLog._();

  static void info(String message) {
    AppLog.info('sync', message);
  }

  static void error(String message, Object error, [StackTrace? stackTrace]) {
    AppLog.error('sync', message, error, stackTrace);
  }
}
