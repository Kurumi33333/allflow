import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('task reminders require exact Android scheduling', () {
    final source = File('lib/services/notifications/notification_service.dart')
        .readAsStringSync();

    expect(source, contains('AndroidScheduleMode.exactAllowWhileIdle'));
    expect(source, contains('requestExactAlarmsPermission'));
    expect(source, contains('canScheduleExactNotifications'));
    expect(source, contains('FlutterTimezone.getLocalTimezone'));
    expect(source, contains('tz.setLocalLocation'));
    expect(source, contains('_taskReminderScheduleMode'));
    expect(source, contains('Exact alarm permission is required'));
    expect(
        source, isNot(contains('AndroidScheduleMode.inexactAllowWhileIdle')));
    expect(source, isNot(contains('_scheduleInexactFallback')));
    expect(source, contains('on PlatformException'));
    expect(source, contains('onDidReceiveBackgroundNotificationResponse'));
  });

  test('Android manifest registers notification action receiver', () {
    final source =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

    expect(
      source,
      contains(
          'com.dexterous.flutterlocalnotifications.ActionBroadcastReceiver'),
    );
    expect(
      source,
      contains(
          'com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver'),
    );
    expect(
      source,
      contains(
        'com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver',
      ),
    );
  });

  test('background notification action waits for task mutation', () {
    final source = File(
      'lib/features/notifications/data/notification_task_action_handler.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('Future<void> notificationTaskActionBackground'),
    );
    expect(source, contains('await handleNotificationTaskAction(response)'));
    expect(
      source,
      isNot(contains('unawaited(handleNotificationTaskAction(response))')),
    );
  });

  test('notification actions refresh the foreground task list', () {
    final providerSource = File(
      'lib/features/notifications/presentation/providers/'
      'notification_task_action_provider.dart',
    ).readAsStringSync();
    final mainSource = File('lib/main.dart').readAsStringSync();
    final coordinatorSource = File(
      'lib/features/tasks/presentation/providers/task_refresh_coordinator.dart',
    ).readAsStringSync();

    expect(providerSource, contains('await handleNotificationTaskAction'));
    expect(providerSource, contains('taskRefreshCoordinatorProvider'));
    expect(mainSource, contains('with WidgetsBindingObserver'));
    expect(mainSource, contains('AppLifecycleState.resumed'));
    expect(mainSource, contains('taskRefreshCoordinatorProvider'));
    expect(coordinatorSource, contains('ref.invalidate(todayTasksProvider)'));
  });

  test('notification actions persist last action diagnostics', () {
    final handlerSource = File(
      'lib/features/notifications/data/notification_task_action_handler.dart',
    ).readAsStringSync();
    final diagnosticsSource = File(
      'lib/services/notifications/notification_action_diagnostics.dart',
    ).readAsStringSync();
    final providerSource = File(
      'lib/features/settings/presentation/providers/'
      'notification_diagnostics_provider.dart',
    ).readAsStringSync();

    expect(handlerSource, contains('NotificationActionDiagnosticsStore.save'));
    expect(handlerSource, contains('NotificationTaskActionOutcome.completed'));
    expect(diagnosticsSource, contains('notifications.last_action_diagnostic'));
    expect(providerSource,
        contains('NotificationActionDiagnosticsStore.loadLast'));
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

  test('debug notification does not expose task action buttons', () {
    final source = File('lib/services/notifications/notification_service.dart')
        .readAsStringSync();
    final debugMethod = source.substring(
      source.indexOf(
        'Future<NotificationTestResult> showDebugNotification()',
      ),
      source.indexOf('Future<bool> scheduleNotification({'),
    );

    expect(debugMethod, isNot(contains('actions: _taskActions')));
    expect(debugMethod, contains('通知权限链路已打通'));
    expect(debugMethod, isNot(contains('测试完成和稍后提醒按钮')));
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
