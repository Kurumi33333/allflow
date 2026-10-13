import 'package:allflow/models/task.dart';
import 'package:allflow/services/notifications/notification_scheduler.dart';
import 'package:allflow/services/notifications/notification_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const notificationsChannel =
      MethodChannel('dexterous.com/flutter/local_notifications');
  const timezoneChannel = MethodChannel('flutter_timezone');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final notificationCalls = <MethodCall>[];
  var exactAlarmPermissionGranted = true;
  var notificationsEnabled = true;

  setUp(() {
    notificationCalls.clear();
    exactAlarmPermissionGranted = true;
    notificationsEnabled = true;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(timezoneChannel, (call) async {
      return 'Asia/Shanghai';
    });
    messenger.setMockMethodCallHandler(notificationsChannel, (call) async {
      notificationCalls.add(call);
      return switch (call.method) {
        'initialize' => true,
        'areNotificationsEnabled' => notificationsEnabled,
        'canScheduleExactNotifications' => exactAlarmPermissionGranted,
        'requestExactAlarmsPermission' => false,
        _ => null,
      };
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(timezoneChannel, null);
    messenger.setMockMethodCallHandler(notificationsChannel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('overdue task reminder repeats daily at the same local time', () async {
    final task = Task(
      id: 'overdue-task',
      userId: 'user-1',
      title: '逾期任务',
      dueAt: DateTime.now().subtract(const Duration(days: 1)),
    );

    await NotificationScheduler.instance.scheduleOverdueReminder(task);

    final scheduleCall = notificationCalls.singleWhere(
      (call) => call.method == 'zonedSchedule',
    );
    final arguments = scheduleCall.arguments as Map<Object?, Object?>;
    expect(
      arguments['matchDateTimeComponents'],
      DateTimeComponents.time.index,
    );
  });

  test('ordinary task reminders remain one-shot', () async {
    final now = DateTime.now();
    final task = Task(
      id: 'upcoming-task',
      userId: 'user-1',
      title: '待办任务',
      dueAt: now.add(const Duration(days: 3)),
    );

    await NotificationScheduler.instance.scheduleForTask(task, now: now);

    final scheduleCalls = notificationCalls.where(
      (call) => call.method == 'zonedSchedule',
    );
    expect(scheduleCalls, isNotEmpty);
    for (final call in scheduleCalls) {
      final arguments = call.arguments as Map<Object?, Object?>;
      expect(arguments, isNot(contains('matchDateTimeComponents')));
    }
  });

  test('inexact focus notification does not require exact-alarm access',
      () async {
    exactAlarmPermissionGranted = false;
    final scheduled = await NotificationService.instance.scheduleNotification(
      id: 987654,
      title: '专注结束',
      body: '专注时间已结束',
      scheduledDate: DateTime.now().add(const Duration(minutes: 25)),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );

    expect(scheduled, isTrue);
    expect(
      notificationCalls.where(
        (call) => call.method == 'canScheduleExactNotifications',
      ),
      isEmpty,
    );
    final scheduleCall = notificationCalls.singleWhere(
      (call) => call.method == 'zonedSchedule',
    );
    final arguments = scheduleCall.arguments as Map<Object?, Object?>;
    final platformSpecifics =
        arguments['platformSpecifics'] as Map<Object?, Object?>;
    expect(
      platformSpecifics['scheduleMode'],
      AndroidScheduleMode.inexactAllowWhileIdle.name,
    );
  });

  test('reports failure without scheduling when notifications are disabled',
      () async {
    notificationsEnabled = false;
    final now = DateTime.now();
    final task = Task(
      id: 'notifications-disabled-task',
      userId: 'user-1',
      title: '通知关闭的任务',
      dueAt: now.add(const Duration(days: 3)),
    );

    final scheduled = await NotificationScheduler.instance.scheduleForTask(
      task,
      leadMinutes: const [0],
      now: now,
    );

    expect(scheduled, isFalse);
    expect(
      notificationCalls.where((call) => call.method == 'zonedSchedule'),
      isEmpty,
    );
  });

  test('rebuild reports when exact reminder scheduling is unavailable',
      () async {
    exactAlarmPermissionGranted = false;
    final now = DateTime.now();
    final task = Task(
      id: 'unscheduled-task',
      userId: 'user-1',
      title: '需要提醒的任务',
      dueAt: now.add(const Duration(days: 3)),
    );

    final scheduled = await NotificationScheduler.instance.rebuildForTask(
      task,
      leadMinutes: const [0],
    );

    expect(scheduled, isFalse);
    expect(
      notificationCalls.where((call) => call.method == 'zonedSchedule'),
      isEmpty,
    );
  });
}
