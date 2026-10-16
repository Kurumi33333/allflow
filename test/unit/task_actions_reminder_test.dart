import 'dart:async';

import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _notificationsChannel =
    MethodChannel('dexterous.com/flutter/local_notifications');
const _timezoneChannel = MethodChannel('flutter_timezone');
final _messenger =
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
final _notificationCalls = <MethodCall>[];
late Completer<void> _firstSchedule;
late Completer<void> _twoSchedules;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    _notificationCalls.clear();
    _firstSchedule = Completer<void>();
    _twoSchedules = Completer<void>();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    _messenger.setMockMethodCallHandler(_timezoneChannel, (call) async {
      return 'Asia/Shanghai';
    });
    _messenger.setMockMethodCallHandler(_notificationsChannel, (call) async {
      _notificationCalls.add(call);
      if (call.method == 'zonedSchedule' && !_firstSchedule.isCompleted) {
        _firstSchedule.complete();
      }
      if (call.method == 'zonedSchedule' &&
          _notificationCalls
                  .where((entry) => entry.method == 'zonedSchedule')
                  .length >=
              2 &&
          !_twoSchedules.isCompleted) {
        _twoSchedules.complete();
      }
      return switch (call.method) {
        'initialize' => true,
        'areNotificationsEnabled' => true,
        'canScheduleExactNotifications' => true,
        _ => null,
      };
    });
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    await container.read(todayTasksProvider.future);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    _messenger.setMockMethodCallHandler(_timezoneChannel, null);
    _messenger.setMockMethodCallHandler(_notificationsChannel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('rescheduling an overdue task preserves its reminder lead times',
      () async {
    final now = DateTime.now();
    final task = Task(
      id: 'overdue-task',
      userId: 'user-1',
      title: '逾期任务',
      dueAt: now.subtract(const Duration(days: 2)),
    );
    await container.read(todayTasksProvider.notifier).addTask(task);
    final originalTask =
        await container.read(taskRepositoryProvider).getById(task.id);

    final reminders = container.read(reminderRepositoryProvider);
    await reminders.replaceForTask(
      task: task,
      leadMinutes: const [0, 30, 1440],
    );
    final rescheduledDueAt = DateTime(
      now.year,
      now.month,
      now.day + 3,
      now.hour,
      now.minute,
      now.second,
    );

    await container
        .read(taskActionsProvider.notifier)
        .rescheduleTask(task, rescheduledDueAt);

    final savedTask =
        await container.read(taskRepositoryProvider).getById(task.id);
    final savedReminders = await reminders.getByTaskId(task.id);
    final savedLeadMinutes = savedReminders
        .map((reminder) =>
            savedTask!.dueAt.difference(reminder.remindAt).inMinutes)
        .toList()
      ..sort();

    expect(savedTask?.dueAt, rescheduledDueAt);
    expect(savedLeadMinutes, [0, 30, 1440]);

    await container
        .read(taskActionsProvider.notifier)
        .rescheduleTask(savedTask!, originalTask!.dueAt);

    final restoredTask =
        await container.read(taskRepositoryProvider).getById(task.id);
    final restoredReminders = await reminders.getByTaskId(task.id);
    final restoredLeadMinutes = restoredReminders
        .map((reminder) =>
            restoredTask!.dueAt.difference(reminder.remindAt).inMinutes)
        .toList()
      ..sort();

    expect(restoredTask?.dueAt, originalTask.dueAt);
    expect(restoredLeadMinutes, [0, 30, 1440]);
  });

  test('creating a task persists and schedules its selected reminders',
      () async {
    final task = Task(
      id: 'task-with-reminders',
      userId: 'user-1',
      title: '提醒链路验收',
      dueAt: DateTime.now().add(const Duration(days: 3)),
    );

    await container.read(taskActionsProvider.notifier).createTask(
      task,
      reminderLeadMinutes: const [0, 30],
    );
    await _firstSchedule.future.timeout(const Duration(seconds: 2));
    await _twoSchedules.future.timeout(const Duration(seconds: 2));

    final savedReminders =
        await container.read(reminderRepositoryProvider).getByTaskId(task.id);
    final savedLeadMinutes = savedReminders
        .map((reminder) => task.dueAt.difference(reminder.remindAt).inMinutes)
        .toList()
      ..sort();
    final scheduleCalls = _notificationCalls
        .where((call) => call.method == 'zonedSchedule')
        .toList();

    expect(savedLeadMinutes, [0, 30]);
    expect(scheduleCalls, hasLength(2));
  });
}
