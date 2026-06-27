import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('task reminders use inexact Android scheduling mode', () {
    final source = File('lib/services/notifications/notification_service.dart')
        .readAsStringSync();

    expect(source, contains('AndroidScheduleMode.inexactAllowWhileIdle'));
    expect(
      source,
      isNot(contains('AndroidScheduleMode.exactAllowWhileIdle')),
    );
    expect(source, isNot(contains('requestExactAlarmsPermission')));
    expect(source, contains('on PlatformException catch'));
  });

  test('task reminder updates cancel stored notification ids', () {
    final actionsSource = File(
            'lib/features/tasks/presentation/providers/task_actions_provider.dart')
        .readAsStringSync();
    final schedulerSource =
        File('lib/services/notifications/notification_scheduler.dart')
            .readAsStringSync();
    final serviceSource =
        File('lib/services/notifications/notification_service.dart')
            .readAsStringSync();

    expect(actionsSource, contains('_cancelReminderNotifications'));
    expect(actionsSource, contains('reminder.notificationId'));
    expect(actionsSource, contains('cancelNotificationIds'));
    expect(schedulerSource, contains('cancelNotificationIds'));
    expect(serviceSource, contains('Future<void> cancelNotifications'));
  });
}
