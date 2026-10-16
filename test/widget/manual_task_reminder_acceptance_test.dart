import 'dart:async';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _notificationsChannel =
    MethodChannel('dexterous.com/flutter/local_notifications');
const _timezoneChannel = MethodChannel('flutter_timezone');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('manual save stores reminders and schedules a notification',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final scheduleCalls = <MethodCall>[];
    final firstSchedule = Completer<void>();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(_timezoneChannel, (call) async {
      return 'Asia/Shanghai';
    });
    messenger.setMockMethodCallHandler(_notificationsChannel, (call) async {
      if (call.method == 'zonedSchedule') {
        scheduleCalls.add(call);
        if (!firstSchedule.isCompleted) firstSchedule.complete();
        return true;
      }
      return switch (call.method) {
        'initialize' => true,
        'areNotificationsEnabled' => true,
        'canScheduleExactNotifications' => true,
        _ => null,
      };
    });

    addTearDown(() async {
      messenger.setMockMethodCallHandler(_timezoneChannel, null);
      messenger.setMockMethodCallHandler(_notificationsChannel, null);
      debugDefaultTargetPlatformOverride = null;
      await database.close();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const EditTaskPage(),
          builder: (context, child) {
            context.l10n;
            return child!;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '提醒链路验收');
    await tester.tap(find.byTooltip('保存'));
    await tester.pumpAndSettle();
    await firstSchedule.future.timeout(const Duration(seconds: 2));
    debugDefaultTargetPlatformOverride = null;

    final tasks = await database.taskDao.getAll();
    expect(tasks, hasLength(1));
    final reminders = await database.reminderDao.getByTaskId(tasks.single.id);
    expect(reminders, hasLength(1));
    expect(scheduleCalls, hasLength(1));
    final outstanding = await database.syncOperationDao.getOutstanding();
    expect(outstanding, hasLength(1));
    expect(outstanding.single.entityType, 'task');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
