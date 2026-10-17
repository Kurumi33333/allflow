import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android declares notification runtime permission', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

    expect(
      manifest,
      contains('android.permission.POST_NOTIFICATIONS'),
    );
  });

  test('Android declares scheduled notification components', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

    expect(
      manifest,
      contains(
        'com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver',
      ),
    );
    expect(
      manifest,
      contains(
        'com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver',
      ),
    );
    expect(manifest, contains('android.permission.RECEIVE_BOOT_COMPLETED'));
  });

  test('Android declares exact alarm permission for required exact reminders',
      () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

    expect(
      manifest,
      contains('android.permission.SCHEDULE_EXACT_ALARM'),
    );
  });

  test('exact alarm permission grant restores plugin-cached alarms', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final receiver = File(
      'android/app/src/main/kotlin/com/kurumi33333/allflow/'
      'ExactAlarmPermissionReceiver.kt',
    ).readAsStringSync();

    expect(manifest, contains('.ExactAlarmPermissionReceiver'));
    expect(
      manifest,
      contains(
          'android.app.action.SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED'),
    );
    expect(receiver, contains('canScheduleExactAlarms()'));
    expect(receiver, contains('ScheduledNotificationBootReceiver().onReceive'));
  });

  test('saved local reminders reconcile on startup and when the app resumes',
      () {
    final provider = File(
      'lib/features/notifications/presentation/providers/'
      'notification_task_action_provider.dart',
    ).readAsStringSync();
    final scheduler =
        File('lib/services/notifications/notification_scheduler.dart')
            .readAsStringSync();
    final main = File('lib/main.dart').readAsStringSync();

    expect(
      provider,
      contains('final reminderRepository = ReminderRepository(_database);'),
    );
    expect(provider, contains('reminderRepository.getFuture(now: now)'));
    expect(provider, contains('TaskRepository(_database).getIncomplete()'));
    expect(provider, contains('rebuildPersistedReminders('));
    expect(provider, contains('canScheduleExactNotifications()'));
    expect(main, contains('.synchronizeLocalReminders()'));
    expect(scheduler, contains('Future<void> rebuildPersistedReminders'));
  });
}
