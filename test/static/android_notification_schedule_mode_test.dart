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
    expect(source, contains('on PlatformException'));
    expect(source, contains('onDidReceiveBackgroundNotificationResponse'));
  });

  test('task reminder notifications expose complete and snooze actions only',
      () {
    final source = File('lib/services/notifications/notification_service.dart')
        .readAsStringSync();

    expect(source, contains('completeTaskActionId'));
    expect(source, contains('snooze10MinutesActionId'));
    expect(source, contains("'完成'"));
    expect(source, contains("'稍后提醒'"));
    expect(source, isNot(contains("'今晚'")));
    expect(source, isNot(contains("'明早'")));
    expect(source, isNot(contains('snoozeTonightActionId')));
    expect(source, isNot(contains('snoozeTomorrowMorningActionId')));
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
