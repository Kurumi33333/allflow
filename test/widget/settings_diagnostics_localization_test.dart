import 'dart:async';

import 'package:allflow/data/sync/sync_diagnostics.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/settings/presentation/providers/notification_diagnostics_provider.dart';
import 'package:allflow/features/settings/presentation/providers/sync_diagnostics_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_diagnostics_section.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_notification_debug_panel.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_sync_diagnostics_panel.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/services/notifications/notification_diagnostics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en_US');
  });

  testWidgets('diagnostics section and notification detail use English',
      (tester) async {
    var result = NotificationTestResult.submitted;
    var notificationSent = 0;

    await tester.pumpWidget(
      _buildTestApp(
        locale: const Locale('en'),
        home: Scaffold(
          body: SettingsDiagnosticsSection(
            isDark: false,
            onSendDebugNotification: () async {
              notificationSent += 1;
              return result;
            },
            onRequestExactAlarmPermission: () async => true,
            loadNotificationDiagnostics: () async =>
                const NotificationDiagnostics(
              notificationsEnabled: true,
              systemPendingCount: 2,
              localFutureReminderCount: 1,
              scheduleModeLabel: 'exactAllowWhileIdle',
              exactAlarmRequired: false,
              exactAlarmPermissionGranted: true,
              lastActionId: 'complete_task',
              lastActionOutcome: '完成成功',
              nextNotificationId: 28,
            ),
            onRetrySync: () async {},
            loadSyncDiagnostics: () async => const SyncDiagnostics(
              runtimeStatus: SyncRuntimeStatus.idle(),
              pendingCount: 0,
              failedCount: 0,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notification test'), findsOneWidget);
    expect(find.text('Sync diagnostics'), findsOneWidget);
    expect(find.text('Runtime log'), findsOneWidget);
    await tester.tap(find.text('Notification test'));
    await tester.pumpAndSettle();

    expect(find.text('Send test notification'), findsOneWidget);
    expect(find.text('System capabilities'), findsOneWidget);
    expect(find.text('Reminder queue'), findsOneWidget);
    expect(find.text('Device & recent activity'), findsOneWidget);
    expect(find.text('Exact alarm while idle'), findsOneWidget);
    expect(find.text('Completed successfully'), findsOneWidget);
    expect(find.text('2 items'), findsOneWidget);
    _expectNoChineseText(tester);

    await tester.tap(find.text('Send test notification'));
    await tester.pump();
    expect(
      find.text('Test notification requested. Check your notification shade.'),
      findsOneWidget,
    );
    expect(notificationSent, 1);
    await _hideCurrentSnackBar(tester);

    result = NotificationTestResult.permissionDenied;
    await tester.tap(find.text('Send test notification'));
    await tester.pump();
    expect(
      find.text(
        'Notifications are disabled. Allow Allflow to send notifications.',
      ),
      findsOneWidget,
    );
    await _hideCurrentSnackBar(tester);

    result = NotificationTestResult.serviceUnavailable;
    await tester.tap(find.text('Send test notification'));
    await tester.pump();
    expect(
      find.text(
        'Notification service is unavailable. Check the runtime log.',
      ),
      findsOneWidget,
    );
    _expectNoChineseText(tester);
  });

  testWidgets('sync diagnostics use English labels, states, and dates',
      (tester) async {
    var retryCount = 0;
    var loadCount = 0;

    await tester.pumpWidget(
      _buildTestApp(
        locale: const Locale('en'),
        home: Scaffold(
          body: SettingsDiagnosticsSection(
            isDark: false,
            onSendDebugNotification: () async =>
                NotificationTestResult.submitted,
            onRequestExactAlarmPermission: () async => true,
            onRetrySync: () async {
              retryCount += 1;
            },
            loadSyncDiagnostics: () async {
              loadCount += 1;
              return SyncDiagnostics(
                runtimeStatus: const SyncRuntimeStatus(
                  phase: SyncPhase.pushing,
                  completed: 2,
                  total: 4,
                ),
                pendingCount: 2,
                failedCount: 1,
                lastSuccessAt: DateTime(2026, 10, 10, 15),
                lastError: 'SocketException: test failure',
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sync diagnostics'));
    await tester.pumpAndSettle();

    expect(find.text('Retry sync now'), findsOneWidget);
    expect(find.text('Current status'), findsOneWidget);
    expect(find.text('Uploading 50%'), findsOneWidget);
    expect(find.text('Pending upload'), findsOneWidget);
    expect(find.text('2 items'), findsOneWidget);
    expect(find.text('Failed queue'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('Most recent success'), findsOneWidget);
    // CLDR 42+ separates the time and day period with U+202F, so derive the
    // expectation from the same locale data instead of a literal space.
    expect(
      find.text(
        DateFormat.yMMMd('en').add_jm().format(DateTime(2026, 10, 10, 15)),
      ),
      findsOneWidget,
    );
    expect(find.text('Most recent error'), findsOneWidget);
    expect(find.text('SocketException: test failure'), findsOneWidget);
    _expectNoChineseText(tester);

    await tester.tap(find.text('Retry sync now'));
    await tester.pumpAndSettle();
    expect(retryCount, 1);
    expect(loadCount, 2);
    _expectNoChineseText(tester);
  });

  testWidgets('sync diagnostics stays alive while its autoDispose future loads',
      (tester) async {
    final diagnosticsCompleter = Completer<SyncDiagnostics>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          syncDiagnosticsProvider.overrideWith(
            (ref) => diagnosticsCompleter.future,
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: SettingsSyncDiagnosticsPanel(onRetrySync: () async {}),
          ),
        ),
      ),
    );
    await tester.pump();
    diagnosticsCompleter.complete(
      const SyncDiagnostics(
        runtimeStatus: SyncRuntimeStatus.idle(),
        pendingCount: 0,
        failedCount: 0,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Current status'), findsOneWidget);
    await tester.tap(find.text('Refresh diagnostics'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Current status'), findsOneWidget);
  });

  testWidgets(
      'notification diagnostics stays alive while its autoDispose future loads',
      (tester) async {
    var loadCount = 0;
    final diagnosticsCompleter = Completer<NotificationDiagnostics>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationDiagnosticsProvider.overrideWith((ref) async {
            loadCount += 1;
            return diagnosticsCompleter.future;
          }),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: SettingsNotificationDebugPanel(
                onSendDebugNotification: () async =>
                    NotificationTestResult.submitted,
                onRequestExactAlarmPermission: () async => true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    diagnosticsCompleter.complete(
      const NotificationDiagnostics(
        notificationsEnabled: true,
        systemPendingCount: 0,
        localFutureReminderCount: 0,
        scheduleModeLabel: 'exactAllowWhileIdle',
        exactAlarmRequired: false,
        exactAlarmPermissionGranted: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('System capabilities'), findsOneWidget);
    final refreshButton = find.text('Refresh diagnostics');
    await tester.ensureVisible(refreshButton);
    await tester.pumpAndSettle();
    await tester.tap(refreshButton);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(loadCount, greaterThan(1));
    expect(find.text('System capabilities'), findsOneWidget);
  });
}

Widget _buildTestApp({required Locale locale, required Widget home}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    ),
  );
}

void _expectNoChineseText(WidgetTester tester) {
  final visibleText = tester
      .widgetList<Text>(find.byType(Text))
      .map((widget) => widget.data ?? widget.textSpan?.toPlainText() ?? '')
      .join(' ');
  expect(RegExp(r'[\u4e00-\u9fff]').hasMatch(visibleText), isFalse);
}

Future<void> _hideCurrentSnackBar(WidgetTester tester) async {
  final sendButton = find.text('Send test notification');
  ScaffoldMessenger.of(tester.element(sendButton)).hideCurrentSnackBar();
  await tester.pumpAndSettle();
}
