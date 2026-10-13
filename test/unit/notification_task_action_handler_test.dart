import 'dart:convert';

import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/notifications/data/notification_task_action_handler.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/tasks/data/task_repository.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:allflow/services/notifications/notification_action_diagnostics.dart';
import 'package:allflow/services/notifications/notification_action_ids.dart';
import 'package:allflow/services/notifications/notification_id_generator.dart';
import 'package:drift/native.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late TaskRepository taskRepo;
  late ReminderRepository reminderRepo;
  late _FakeNotificationTaskActionScheduler scheduler;

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    taskRepo = TaskRepository(db);
    reminderRepo = ReminderRepository(db);
    scheduler = _FakeNotificationTaskActionScheduler();
  });

  tearDown(() async {
    await db.close();
  });

  test('complete action marks task done and clears reminders', () async {
    final task = await taskRepo.create(
      _task(id: 'task-complete', title: '打羽毛球'),
    );
    await reminderRepo.replaceForTask(task: task, leadMinutes: const [0]);

    await handleNotificationTaskAction(
      _response(
        actionId: NotificationActionIds.completeTask,
        payload: 'task:${task.id}',
      ),
      database: db,
      scheduler: scheduler,
      now: DateTime(2026, 6, 30, 12),
    );

    final updated = await taskRepo.getById(task.id);
    final reminders = await reminderRepo.getByTaskId(task.id);
    final ops = await db.syncOperationDao.getPendingForEntity(
      entityType: 'task',
      entityId: task.id,
    );

    expect(updated?.isCompleted, isTrue);
    expect(updated?.status, TaskStatus.completed);
    expect(updated?.completedAt, isNotNull);
    final diagnostic = await NotificationActionDiagnosticsStore.loadLast();
    expect(diagnostic?.actionId, NotificationActionIds.completeTask);
    expect(diagnostic?.outcome, '完成成功');
    expect(diagnostic?.taskId, task.id);
    expect(reminders, isEmpty);
    expect(scheduler.cancelForTaskIds, [task.id]);
    expect(
      scheduler.cancelledNotificationIds,
      contains(NotificationIdGenerator.leadBefore(task.id, 0)),
    );
    expect(jsonDecode(ops.single.payloadJson)['status'], 'completed');
  });

  test('notification completion resets checklist on the next occurrence',
      () async {
    final task = await taskRepo.create(
      Task(
        id: 'recurring-checklist-task',
        userId: 'user-1',
        title: '每日复习',
        dueAt: DateTime(2026, 6, 30, 18),
        recurrenceRule: TaskRecurrenceRule.daily(),
        checklistItems: const [
          TaskChecklistItem(
            id: 'step-1',
            title: '复习旧词',
            isCompleted: true,
          ),
          TaskChecklistItem(id: 'step-2', title: '学习新词'),
        ],
      ),
    );

    await handleNotificationTaskAction(
      _response(
        actionId: NotificationActionIds.completeTask,
        payload: 'task:${task.id}',
      ),
      database: db,
      scheduler: scheduler,
      now: DateTime(2026, 6, 30, 18),
    );

    final next = (await taskRepo.getAll()).singleWhere(
      (candidate) => candidate.recurrenceSourceTaskId == task.id,
    );
    expect(
      next.checklistItems.map((item) => item.title),
      ['复习旧词', '学习新词'],
    );
    expect(next.checklistItems.every((item) => !item.isCompleted), isTrue);
  });

  test('snooze action replaces reminders with a 10 minute reminder', () async {
    final now = DateTime(2026, 6, 30, 12);
    final task = await taskRepo.create(
      _task(id: 'task-snooze', title: '交作业'),
    );
    await reminderRepo.replaceForTask(task: task, leadMinutes: const [0]);

    await handleNotificationTaskAction(
      _response(
        actionId: NotificationActionIds.snooze10Minutes,
        payload: 'task:${task.id}',
      ),
      database: db,
      scheduler: scheduler,
      now: now,
    );

    final reminders = await reminderRepo.getByTaskId(task.id);

    expect(reminders, hasLength(1));
    expect(reminders.single.remindAt, now.add(const Duration(minutes: 10)));
    expect(scheduler.cancelForTaskIds, [task.id]);
    expect(scheduler.snoozedTaskIds, [task.id]);
    expect(
      scheduler.snoozedReminderTimes.single,
      now.add(const Duration(minutes: 10)),
    );
  });

  test('failed snooze scheduling is reported and its local reminder is kept',
      () async {
    final now = DateTime(2026, 6, 30, 12);
    final task = await taskRepo.create(
      _task(id: 'task-snooze-failed', title: '交作业'),
    );
    scheduler.snoozedReminderScheduleResult = false;

    await handleNotificationTaskAction(
      _response(
        actionId: NotificationActionIds.snooze10Minutes,
        payload: 'task:${task.id}',
      ),
      database: db,
      scheduler: scheduler,
      now: now,
    );

    final reminders = await reminderRepo.getByTaskId(task.id);
    final diagnostic = await NotificationActionDiagnosticsStore.loadLast();

    expect(diagnostic?.outcome, '处理失败');
    expect(reminders, hasLength(1));
    expect(reminders.single.remindAt, now.add(const Duration(minutes: 10)));
  });

  test('invalid payload and completed tasks are ignored', () async {
    final task = await taskRepo.create(
      _task(id: 'task-ignore', title: '已处理'),
    );
    await taskRepo.complete(task.id);
    await reminderRepo.replaceForTask(task: task, leadMinutes: const [0]);

    await handleNotificationTaskAction(
      _response(
        actionId: NotificationActionIds.completeTask,
        payload: 'task:${task.id}',
      ),
      database: db,
      scheduler: scheduler,
    );
    await handleNotificationTaskAction(
      _response(
        actionId: NotificationActionIds.snooze10Minutes,
        payload: 'source:${task.id}',
      ),
      database: db,
      scheduler: scheduler,
    );

    final reminders = await reminderRepo.getByTaskId(task.id);

    expect(reminders, hasLength(1));
    expect(scheduler.cancelForTaskIds, isEmpty);
    expect(scheduler.snoozedTaskIds, isEmpty);
  });
}

NotificationResponse _response({
  required String actionId,
  required String payload,
}) {
  return NotificationResponse(
    id: 1,
    actionId: actionId,
    payload: payload,
    notificationResponseType:
        NotificationResponseType.selectedNotificationAction,
  );
}

Task _task({
  required String id,
  required String title,
}) {
  return Task(
    id: id,
    userId: 'user-1',
    title: title,
    dueAt: DateTime(2026, 6, 30, 18),
  );
}

class _FakeNotificationTaskActionScheduler
    implements NotificationTaskActionScheduler {
  final cancelledNotificationIds = <int>[];
  final cancelForTaskIds = <String>[];
  final snoozedTaskIds = <String>[];
  final snoozedReminderTimes = <DateTime>[];
  bool snoozedReminderScheduleResult = true;

  @override
  Future<void> cancelNotificationIds(Iterable<int> notificationIds) async {
    cancelledNotificationIds.addAll(notificationIds);
  }

  @override
  Future<void> cancelForTask(String taskId) async {
    cancelForTaskIds.add(taskId);
  }

  @override
  Future<bool> scheduleSnoozedReminder(Task task, DateTime remindAt) async {
    snoozedTaskIds.add(task.id);
    snoozedReminderTimes.add(remindAt);
    return snoozedReminderScheduleResult;
  }

  @override
  Future<void> rebuildForTask(
    Task task, {
    Iterable<int> leadMinutes = taskReminderRequiredLeadMinutes,
  }) async {}
}
