import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('background service futures use AppLog.fireAndReport', () {
    final files = [
      'lib/core/providers/sync_provider.dart',
      'lib/features/notifications/presentation/providers/'
          'notification_task_action_provider.dart',
      'lib/features/tasks/presentation/providers/task_actions_provider.dart',
      'lib/features/spaces/presentation/providers/shared_tasks_provider.dart',
      'lib/main.dart',
    ];

    for (final path in files) {
      final source = File(path).readAsStringSync();

      expect(source, contains('AppLog.fireAndReport'), reason: path);
      expect(source, isNot(contains('unawaited(')), reason: path);
    }
  });

  test('debug logging goes through AppLog in shared services', () {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where(
            (file) => !_path(file.path).endsWith('core/logging/app_log.dart'));

    for (final path in files) {
      final source = path.readAsStringSync();

      expect(source, isNot(contains('debugPrint(')), reason: path.path);
      expect(source, isNot(contains('unawaited(')), reason: path.path);
    }
  });
}

String _path(String path) => path.replaceAll('\\', '/');
