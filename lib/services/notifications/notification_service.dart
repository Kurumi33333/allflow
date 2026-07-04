import 'dart:async';

import 'package:allflow/core/logging/app_log.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:allflow/features/notifications/data/notification_task_action_handler.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/services/notifications/notification_action_ids.dart';
import 'package:allflow/services/notifications/notification_id_generator.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();
  static const _reminderChannelId = 'allflow_reminders';
  static const _reminderChannelName = 'Task Reminders';
  static const _reminderChannelDescription = 'Notifications for task deadlines';
  static const completeTaskActionId = NotificationActionIds.completeTask;
  static const snooze10MinutesActionId = NotificationActionIds.snooze10Minutes;
  static const _taskActions = [
    AndroidNotificationAction(
      completeTaskActionId,
      '完成',
    ),
    AndroidNotificationAction(
      snooze10MinutesActionId,
      '稍后提醒',
    ),
  ];

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final _responses = StreamController<NotificationResponse>.broadcast();

  bool _initialized = false;
  bool _available = true;
  bool _exactAlarmRequestAttempted = false;

  Stream<NotificationResponse> get notificationResponses => _responses.stream;

  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    await _configureLocalTimezone();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: _handleNotificationResponse,
        onDidReceiveBackgroundNotificationResponse:
            notificationTaskActionBackground,
      );
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      final launchResponse = launchDetails?.notificationResponse;
      if ((launchDetails?.didNotificationLaunchApp ?? false) &&
          launchResponse != null) {
        scheduleMicrotask(() => _handleNotificationResponse(launchResponse));
      }
    } catch (_) {
      _available = false;
    }
    _initialized = true;
  }

  Future<void> _configureLocalTimezone() async {
    try {
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
      AppLog.info('notifications', 'timezone=${localTimezone.identifier}');
    } catch (error, stackTrace) {
      AppLog.error(
        'notifications',
        'timezone initialization failed',
        error,
        stackTrace,
      );
    }
  }

  void _handleNotificationResponse(NotificationResponse response) {
    if (!_responses.isClosed) {
      _responses.add(response);
    }
  }

  Future<bool> requestPermission() async {
    return requestNotificationsPermission();
  }

  Future<bool> requestNotificationsPermission() async {
    if (!_initialized) await initialize();
    if (!_available) return false;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? true;
    }
    return true;
  }

  Future<bool> areNotificationsEnabled() async {
    if (!_initialized) await initialize();
    if (!_available) return false;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.areNotificationsEnabled() ?? true;
    }
    return true;
  }

  Future<bool> canScheduleExactNotifications() async {
    if (!_initialized) await initialize();
    if (!_available) return false;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.canScheduleExactNotifications() ?? false;
    }
    return true;
  }

  Future<bool> requestExactAlarmsPermission() async {
    if (!_initialized) await initialize();
    if (!_available) return false;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestExactAlarmsPermission() ?? false;
    }
    return true;
  }

  Future<int> pendingNotificationCount() async {
    if (!_initialized) await initialize();
    if (!_available) return 0;

    final pending = await _plugin.pendingNotificationRequests();
    return pending.length;
  }

  Future<bool> showDebugNotification() async {
    if (!_initialized) await initialize();
    if (!_available) return false;

    final granted = await requestNotificationsPermission();
    if (!granted) return false;

    const androidDetails = AndroidNotificationDetails(
      _reminderChannelId,
      _reminderChannelName,
      channelDescription: _reminderChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      id: NotificationIdGenerator.debugTest(),
      title: 'allflow 通知测试',
      body: '通知权限链路已打通',
      notificationDetails: details,
    );
    return true;
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    bool includeTaskActions = false,
  }) async {
    if (!_initialized) await initialize();
    if (!_available) return;

    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);
    if (tzDate.isBefore(tz.TZDateTime.now(tz.local))) return;

    const androidDetails = AndroidNotificationDetails(
      _reminderChannelId,
      _reminderChannelName,
      channelDescription: _reminderChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      actions: _taskActions,
    );
    final androidDetailsWithoutActions = AndroidNotificationDetails(
      _reminderChannelId,
      _reminderChannelName,
      channelDescription: _reminderChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    final details = NotificationDetails(
      android:
          includeTaskActions ? androidDetails : androidDetailsWithoutActions,
      iOS: iosDetails,
    );
    final scheduleMode = await _taskReminderScheduleMode();

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzDate,
        notificationDetails: details,
        androidScheduleMode: scheduleMode,
        payload: payload,
      );
    } on PlatformException {
      if (scheduleMode == AndroidScheduleMode.exactAllowWhileIdle) {
        await _scheduleInexactFallback(
          id: id,
          title: title,
          body: body,
          scheduledDate: tzDate,
          notificationDetails: details,
          payload: payload,
        );
      }
      // Keep task saves resilient when the platform rejects scheduling.
    }
  }

  Future<AndroidScheduleMode> _taskReminderScheduleMode() async {
    if (await canScheduleExactNotifications()) {
      return AndroidScheduleMode.exactAllowWhileIdle;
    }
    if (!_exactAlarmRequestAttempted) {
      _exactAlarmRequestAttempted = true;
      await requestExactAlarmsPermission();
      if (await canScheduleExactNotifications()) {
        return AndroidScheduleMode.exactAllowWhileIdle;
      }
    }
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }

  Future<void> _scheduleInexactFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    String? payload,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
    } on PlatformException {
      // Keep task saves resilient when the platform rejects scheduling.
    }
  }

  Future<void> cancelNotification(int id) async {
    if (!_initialized) await initialize();
    if (!_available) return;
    await _plugin.cancel(id: id);
  }

  Future<void> cancelNotifications(Iterable<int> ids) async {
    if (!_initialized) await initialize();
    if (!_available) return;
    for (final id in ids.toSet()) {
      await _plugin.cancel(id: id);
    }
  }

  Future<void> cancelAllForTask(String taskId) async {
    if (!_initialized) await initialize();
    if (!_available) return;
    for (final minutes in allowedReminderLeadMinutes) {
      await _plugin.cancel(
          id: NotificationIdGenerator.leadBefore(taskId, minutes));
    }
    await _plugin.cancel(id: NotificationIdGenerator.overdue(taskId));
  }

  Future<void> cancelAll() async {
    if (!_initialized) await initialize();
    if (!_available) return;
    await _plugin.cancelAll();
  }
}
