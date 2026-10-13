import 'package:allflow/core/mappers/task_mapper.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/notifications/presentation/providers/notification_task_action_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/notifications/notification_id_generator.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const notificationsChannel =
      MethodChannel('dexterous.com/flutter/local_notifications');
  const timezoneChannel = MethodChannel('flutter_timezone');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final notificationCalls = <MethodCall>[];

  setUp(() {
    notificationCalls.clear();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(timezoneChannel, (call) async {
      return 'Asia/Shanghai';
    });
    messenger.setMockMethodCallHandler(notificationsChannel, (call) async {
      notificationCalls.add(call);
      return switch (call.method) {
        'initialize' => true,
        'areNotificationsEnabled' => true,
        'canScheduleExactNotifications' => true,
        'pendingNotificationRequests' => <Object?>[],
        _ => null,
      };
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(timezoneChannel, null);
    messenger.setMockMethodCallHandler(notificationsChannel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('recovery backfills synced tasks and schedules overdue tasks', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final now = DateTime.now();
    final futureDueAt = DateTime(
      now.year,
      now.month,
      now.day + 2,
      now.hour,
      now.minute,
      now.second,
    );
    final futureTask = Task(
      id: 'synced-future-task',
      userId: 'user-1',
      title: '同步后的任务',
      dueAt: futureDueAt,
    );
    final overdueTask = Task(
      id: 'overdue-task',
      userId: 'user-1',
      title: '逾期任务',
      dueAt: now.subtract(const Duration(days: 2)),
    );
    await database.taskDao.insert(taskToCompanion(futureTask));
    await database.taskDao.insert(taskToCompanion(overdueTask));

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
    addTearDown(container.dispose);
    addTearDown(database.close);

    await container
        .read(notificationTaskActionProvider)
        .synchronizeLocalReminders();

    final persistedReminders = await ReminderRepository(database).getFuture(
      now: now,
    );
    expect(persistedReminders, hasLength(1));
    expect(persistedReminders.single.taskId, futureTask.id);
    expect(persistedReminders.single.remindAt, futureTask.dueAt);

    final scheduledArguments = notificationCalls
        .where((call) => call.method == 'zonedSchedule')
        .map((call) => call.arguments as Map<Object?, Object?>)
        .toList();
    expect(scheduledArguments, hasLength(2));

    final taskReminder = scheduledArguments.singleWhere(
      (arguments) => arguments['title'] == '任务提醒',
    );
    expect(
      taskReminder['id'],
      NotificationIdGenerator.leadBefore(futureTask.id, 0),
    );

    final overdueReminder = scheduledArguments.singleWhere(
      (arguments) => arguments['title'] == '任务已逾期',
    );
    expect(
      overdueReminder['id'],
      NotificationIdGenerator.overdue(overdueTask.id),
    );
    expect(
      overdueReminder['matchDateTimeComponents'],
      DateTimeComponents.time.index,
    );
  });
}
