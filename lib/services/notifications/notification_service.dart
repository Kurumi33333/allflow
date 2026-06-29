import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/services/notifications/notification_id_generator.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();
  static const _reminderChannelId = 'allflow_reminders';
  static const _reminderChannelName = 'Task Reminders';
  static const _reminderChannelDescription = 'Notifications for task deadlines';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();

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

    await _plugin.initialize(settings: initSettings);
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    return requestNotificationsPermission();
  }

  Future<bool> requestNotificationsPermission() async {
    if (!_initialized) await initialize();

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

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.areNotificationsEnabled() ?? true;
    }
    return true;
  }

  Future<int> pendingNotificationCount() async {
    if (!_initialized) await initialize();

    final pending = await _plugin.pendingNotificationRequests();
    return pending.length;
  }

  Future<bool> showDebugNotification() async {
    if (!_initialized) await initialize();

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
      body: '系统通知链路已打通',
      notificationDetails: details,
    );
    return true;
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    if (!_initialized) await initialize();

    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);
    if (tzDate.isBefore(tz.TZDateTime.now(tz.local))) return;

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

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } on PlatformException {
      // Keep task saves resilient when the platform rejects scheduling.
    }
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id: id);
  }

  Future<void> cancelNotifications(Iterable<int> ids) async {
    for (final id in ids.toSet()) {
      await _plugin.cancel(id: id);
    }
  }

  Future<void> cancelAllForTask(String taskId) async {
    for (final minutes in allowedReminderLeadMinutes) {
      await _plugin.cancel(
          id: NotificationIdGenerator.leadBefore(taskId, minutes));
    }
    await _plugin.cancel(id: NotificationIdGenerator.overdue(taskId));
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
