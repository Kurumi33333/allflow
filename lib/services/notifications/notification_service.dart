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
import 'package:allflow/services/notifications/notification_diagnostics.dart';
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
  Future<void>? _initialization;

  Stream<NotificationResponse> get notificationResponses => _responses.stream;
  bool get isAvailable => _initialized && _available;

  Future<void> initialize() {
    if (_initialized) return Future<void>.value();
    return _initialization ??= _initialize().whenComplete(() {
      _initialization = null;
    });
  }

  Future<void> _initialize() async {
    try {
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
      _available = true;
      _initialized = true;
    } catch (error, stackTrace) {
      _available = false;
      _initialized = false;
      AppLog.error(
        'notifications',
        'service initialization failed',
        error,
        stackTrace,
      );
    }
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

  Future<Set<int>> pendingNotificationIds() async {
    if (!_initialized) await initialize();
    if (!_available) return const {};

    final pending = await _plugin.pendingNotificationRequests();
    return pending.map((request) => request.id).toSet();
  }

  Future<NotificationTestResult> showDebugNotification() async {
    if (!_initialized) await initialize();
    if (!_available) return NotificationTestResult.serviceUnavailable;

    final granted = await requestNotificationsPermission();
    if (!granted) return NotificationTestResult.permissionDenied;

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
    return NotificationTestResult.submitted;
  }

  Future<bool> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    bool includeTaskActions = false,
    DateTimeComponents? matchDateTimeComponents,
    AndroidScheduleMode? androidScheduleMode,
  }) async {
    if (!_initialized) await initialize();
    if (!_available) return false;
    if (!await areNotificationsEnabled()) return false;

    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);
    if (tzDate.isBefore(tz.TZDateTime.now(tz.local))) return false;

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
    late final AndroidScheduleMode scheduleMode;
    try {
      scheduleMode = androidScheduleMode ?? await _taskReminderScheduleMode();
    } catch (error, stackTrace) {
      AppLog.error(
        'notifications',
        'exact reminder scheduling unavailable (id=$id, at=${tzDate.toIso8601String()})',
        error,
        stackTrace,
      );
      return false;
    }

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzDate,
        notificationDetails: details,
        androidScheduleMode: scheduleMode,
        payload: payload,
        matchDateTimeComponents: matchDateTimeComponents,
      );
      return true;
    } on PlatformException catch (error, stackTrace) {
      AppLog.error(
        'notifications',
        'exact reminder scheduling failed (id=$id, at=${tzDate.toIso8601String()})',
        error,
        stackTrace,
      );
      return false;
    } catch (error, stackTrace) {
      AppLog.error(
        'notifications',
        'notification scheduling failed',
        error,
        stackTrace,
      );
      return false;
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
    throw StateError(
      'Exact alarm permission is required to schedule on-time task reminders.',
    );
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
