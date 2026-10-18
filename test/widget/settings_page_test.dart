import 'dart:async';

import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme_preset.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_diagnostics_widgets.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/data/sync/sync_diagnostics.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/services/notifications/notification_diagnostics.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_color_swatch_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
import 'package:allflow/shared/widgets/actions/app_switch.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_large_title_sliver_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

void main() {
  testWidgets('settings groups use shared radii and clip option ink',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final appCards = tester.widgetList<AppCard>(find.byType(AppCard)).toList();

    expect(appCards, isNotEmpty);
    for (final card in appCards) {
      expect(card.borderRadius ?? AppRadius.card, AppSpacing.lg);
    }

    final themeRow = find.ancestor(
      of: find.text('应用主题'),
      matching: find.byType(AppActionRow),
    );
    final rowMaterials = tester.widgetList<Material>(
      find.ancestor(of: themeRow.first, matching: find.byType(Material)),
    );
    expect(
      rowMaterials.any(
        (material) =>
            material.clipBehavior == Clip.antiAlias && material.shape != null,
      ),
      isTrue,
    );
    expect(
      tester
          .widget<InkWell>(
            find.descendant(
              of: themeRow.first,
              matching: find.byType(InkWell),
            ),
          )
          .customBorder,
      isNotNull,
    );

    final lastPreferenceRow = find.ancestor(
      of: find.text('每日摘要'),
      matching: find.byType(AppActionRow),
    );
    expect(
      tester
          .widget<InkWell>(
            find.descendant(
              of: lastPreferenceRow.first,
              matching: find.byType(InkWell),
            ),
          )
          .customBorder,
      isNotNull,
    );

    await tester.scrollUntilVisible(find.text('个人资料'), 120);
    await tester.pump();

    final profileCard = tester.widget<AppCard>(
      find
          .ancestor(
            of: find.text('个人资料'),
            matching: find.byType(AppCard),
          )
          .first,
    );
    expect(profileCard.borderRadius ?? AppRadius.card, AppSpacing.lg);
  });

  testWidgets('settings page uses shared large title header', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppLargeTitlePageScaffold), findsOneWidget);
    expect(find.byType(AppLargeTitleSliverHeader), findsOneWidget);
    expect(find.byType(AppGlassAppBar), findsNothing);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(AppHeaderRoundIconAction), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.text('设置'), findsOneWidget);
  });

  testWidgets('settings rows use fixed compact height and no descriptions',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final entry in [
      ('应用主题', '跟随系统'),
      ('默认提醒', '1 个提醒'),
      ('减少动态效果', null),
      ('高刷新率', null),
      ('每日摘要', null),
      ('保存原文到任务', null),
      ('AI 解析隐私', null),
      ('个人资料', 'allflow 用户'),
      ('应用版本', null),
      ('通知测试', '测试'),
      ('同步诊断', '诊断'),
      ('运行日志', '查看'),
    ]) {
      await tester.scrollUntilVisible(find.text(entry.$1), 120);
      await tester.pump();

      final row = find.ancestor(
        of: find.text(entry.$1),
        matching: find.byType(AppActionRow),
      );
      expect(
        tester.getSize(row.first).height,
        AppActionTokens.settingsRowHeight,
      );

      if (entry.$2 != null) {
        expect(find.text(entry.$2!), findsOneWidget);
      }

      if (entry.$1 == '应用主题') {
        final preferencesCard = find.ancestor(
          of: find.text('应用主题'),
          matching: find.byType(SettingsSectionCard),
        );
        expect(
          find.descendant(
            of: preferencesCard.first,
            matching: find.text('通知测试'),
          ),
          findsNothing,
        );
      }

      if (entry.$1 == '通知测试') {
        final diagnosticsCard = find.ancestor(
          of: find.text('通知测试'),
          matching: find.byType(SettingsSectionCard),
        );
        expect(find.text('诊断与支持'), findsOneWidget);
        expect(
          find.descendant(
            of: diagnosticsCard.first,
            matching: find.text('同步诊断'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: diagnosticsCard.first,
            matching: find.text('运行日志'),
          ),
          findsOneWidget,
        );
      }
    }

    expect(find.text('保留捕获时的原始内容'), findsNothing);
    expect(find.text('数据会发送给 DeepSeek 进行分析'), findsNothing);
    expect(find.text('保存后会同步到当前账号资料与本地缓存'), findsNothing);
  });

  testWidgets('settings exposes app version and Talker log monitor',
      (tester) async {
    PackageInfo.setMockInitialValues(
      appName: 'allflow',
      packageName: 'com.allflow.app',
      version: '1.2.3',
      buildNumber: '45',
      buildSignature: '',
    );
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('应用版本'), 120);
    await tester.pump();

    expect(find.text('1.2.3+45'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('运行日志'), 120);
    await tester.pump();
    await tester.tap(find.text('运行日志'));
    await tester.pumpAndSettle();

    expect(find.byType(TalkerScreen), findsOneWidget);
    expect(find.text('运行日志'), findsWidgets);
  });

  testWidgets('settings switches do not flash fullscreen saving scrim',
      (tester) async {
    final store = _SlowBoolPreferencesStore();
    addTearDown(store.completeBoolWrites);
    SharedPreferencesStorePlatform.instance = store;
    SharedPreferences.resetStatic();
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('每日摘要'), 120);
    await tester.pump();
    await tester.tap(find.text('每日摘要'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('启用每日摘要'));
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsNothing);
    store.completeBoolWrites();
  });

  testWidgets('settings navigates all disclosure rows to detail pages',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('应用主题'));
    await tester.pumpAndSettle();

    expect(find.text('浅色模式'), findsNothing);
    expect(find.text('深色模式'), findsNothing);
    expect(find.text('Auto'), findsNothing);
    expect(_themeModeButton(AppIcons.wb_sunny), findsOneWidget);
    expect(_themeModeButton(AppIcons.dark_mode), findsNothing);
    final themeCard = find.ancestor(
      of: _themeModeButton(AppIcons.wb_sunny),
      matching: find.byType(AppCard),
    );
    expect(
      find.descendant(of: themeCard, matching: find.text('跟随系统')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: themeCard, matching: find.byType(AppIconButton)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: themeCard, matching: find.byType(AppSwitch)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: themeCard, matching: find.byType(Divider)),
      findsNothing,
    );

    await tester.tap(find.byTooltip('返回').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('默认提醒'));
    await tester.pumpAndSettle();

    expect(find.text('系统兜底规则'), findsOneWidget);
    expect(find.text('额外提醒'), findsOneWidget);

    await tester.tap(find.byTooltip('返回').last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('AI 解析隐私'), 120);
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI 解析隐私'));
    await tester.pumpAndSettle();

    expect(find.text('服务提供方'), findsOneWidget);
    expect(find.text('DeepSeek'), findsOneWidget);

    await tester.tap(find.byTooltip('返回').last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('个人资料'), 120);
    await tester.pump();
    await tester.tap(find.text('个人资料'));
    await tester.pumpAndSettle();

    expect(find.text('账号资料'), findsOneWidget);
    expect(find.text('保存'), findsOneWidget);
  });

  testWidgets('settings row shows press feedback before navigating',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('应用主题')),
    );
    await tester.pump();
    await gesture.up();
    await tester.pump(
      AppMotion.pressMinVisible - const Duration(milliseconds: 1),
    );

    expect(find.byType(SettingsDetailPage), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsDetailPage), findsOneWidget);
  });

  testWidgets('default reminders keep fallback rules read-only',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('默认提醒'));
    await tester.pumpAndSettle();

    expect(find.text('系统兜底规则'), findsOneWidget);
    expect(find.text('系统会始终保留兜底提醒，可按需开启额外提醒'), findsOneWidget);
    expect(find.text('提前 1 天'), findsNothing);
    expect(find.text('准时'), findsOneWidget);
    expect(find.text('筛选提醒'), findsNothing);
    expect(find.text('新增与摘要'), findsNothing);
    expect(find.byType(Chip), findsNothing);
  });

  testWidgets('default reminders use fixed selectable extra options',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('默认提醒'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.byType(AppSegmentedControl), findsNothing);
    expect(find.text('前5分钟'), findsOneWidget);
    expect(find.text('前十分钟'), findsOneWidget);
    expect(find.text('前半小时'), findsOneWidget);
    expect(find.text('前六小时'), findsOneWidget);
    expect(find.text('前一天'), findsOneWidget);
    expect(find.text('前三天'), findsOneWidget);
    expect(find.text('系统会在到期时间不足时自动跳过过早提醒'), findsOneWidget);

    await tester.tap(find.text('前半小时'));
    await tester.pumpAndSettle();

    AppSwitch optionSwitch(String label) {
      final row = find.ancestor(
        of: find.text(label),
        matching: find.byType(AppActionRow),
      );
      return tester.widget<AppSwitch>(
        find.descendant(of: row, matching: find.byType(AppSwitch)),
      );
    }

    expect(optionSwitch('前半小时').value, isTrue);

    await tester.tap(find.text('前半小时'));
    await tester.pumpAndSettle();

    expect(optionSwitch('前半小时').value, isFalse);
    expect(find.text('准时'), findsOneWidget);
  });

  testWidgets('daily summary opens dedicated detail page', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('每日摘要'), 120);
    await tester.pump();
    await tester.tap(find.text('每日摘要'));
    await tester.pumpAndSettle();

    expect(find.text('启用每日摘要'), findsOneWidget);
    expect(find.text('摘要时间'), findsOneWidget);
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text('摘要时间'),
          matching: find.byType(AppActionRow),
        ),
        matching: find.text('08:00'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('daily summary time editor is a separate compact container',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('每日摘要'), 120);
    await tester.pump();
    await tester.tap(find.text('每日摘要'));
    await tester.pumpAndSettle();

    expect(find.text('摘要时间 08:00'), findsNothing);
    expect(find.text('摘要时间'), findsOneWidget);
    final switchCard = tester.element(
      find
          .ancestor(
            of: find.text('启用每日摘要'),
            matching: find.byType(AppCard),
          )
          .first,
    );
    final timeCard = tester.element(
      find
          .ancestor(
            of: find.text('摘要时间'),
            matching: find.byType(AppCard),
          )
          .first,
    );
    expect(timeCard, isNot(switchCard));

    final timeRow = find.ancestor(
      of: find.text('摘要时间'),
      matching: find.byType(AppActionRow),
    );
    expect(timeRow, findsOneWidget);
    expect(find.descendant(of: timeRow, matching: find.text('08:00')),
        findsOneWidget);
    expect(
      find.descendant(of: timeRow, matching: find.byType(AppButton)),
      findsNothing,
    );
  });

  testWidgets('settings provider always preserves fallback reminders',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(settingsProvider.notifier)
        .setReminderLeadMinutes(const [30]);

    expect(
      container.read(settingsProvider).reminderLeadMinutes,
      containsAll(<int>[0, 30]),
    );
    expect(container.read(settingsProvider).reminderLeadMinutes,
        isNot(contains(1440)));
  });

  testWidgets('high refresh rate setting defaults on and persists',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(settingsProvider).highRefreshRate, isTrue);

    await container.read(settingsProvider.notifier).setHighRefreshRate(false);

    expect(container.read(settingsProvider).highRefreshRate, isFalse);
    expect(prefs.getBool('settings.high_refresh_rate'), isFalse);
  });

  testWidgets('settings notification debug detail reports test outcomes',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var sendCount = 0;
    var diagnosticsLoadCount = 0;
    var testResult = NotificationTestResult.submitted;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SettingsPage(
            onSendDebugNotification: () async {
              sendCount += 1;
              return testResult;
            },
            loadNotificationDiagnostics: () async {
              diagnosticsLoadCount += 1;
              return NotificationDiagnostics(
                notificationsEnabled: true,
                systemPendingCount: 2,
                localFutureReminderCount: 3,
                scheduleModeLabel: 'exactAllowWhileIdle',
                exactAlarmRequired: false,
                exactAlarmPermissionGranted: true,
                lastActionId: 'complete_task',
                lastActionOutcome: '完成成功',
                lastActionTaskId: 'task-done',
                lastActionAt: DateTime(2026, 6, 30, 12),
                nextReminderAt: DateTime.now().add(const Duration(minutes: 30)),
                nextNotificationId: 41 + diagnosticsLoadCount,
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('通知测试'));
    await tester.pumpAndSettle();

    expect(find.text('发送测试通知'), findsOneWidget);
    expect(find.text('系统能力'), findsOneWidget);
    expect(find.text('提醒队列'), findsOneWidget);
    expect(find.text('设备与最近操作'), findsOneWidget);
    expect(find.text('通知权限'), findsOneWidget);
    expect(find.text('已开启'), findsWidgets);
    expect(find.text('系统待触发'), findsOneWidget);
    expect(find.text('2 条'), findsOneWidget);
    expect(find.text('本地未来提醒'), findsOneWidget);
    expect(find.text('3 条'), findsOneWidget);
    expect(find.text('调度模式'), findsOneWidget);
    expect(find.text('精确闹钟（允许待机）'), findsOneWidget);
    expect(find.text('精确闹钟权限'), findsOneWidget);
    expect(find.text('已授权'), findsOneWidget);
    expect(find.text('准时性'), findsOneWidget);
    expect(find.text('正常'), findsOneWidget);
    expect(find.text('最近动作'), findsOneWidget);
    expect(find.text('complete_task'), findsOneWidget);
    expect(find.text('动作结果'), findsOneWidget);
    expect(find.text('完成成功'), findsOneWidget);
    expect(find.text('动作任务'), findsOneWidget);
    expect(find.text('task-done'), findsOneWidget);
    expect(find.text('动作时间'), findsOneWidget);
    expect(find.text('下个通知 ID'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(find.text('后台限制'), findsOneWidget);
    expect(find.text('需手动检查'), findsOneWidget);
    final diagnosticRows = tester.widgetList<SettingsDiagnosticsRow>(
        find.byType(SettingsDiagnosticsRow));
    expect(diagnosticRows.every((row) => row.grouped), isTrue);
    expect(find.text('后台提醒排查'), findsOneWidget);
    expect(
      find.text('若任务只在打开 allflow 后才提醒，请在系统设置中允许后台运行、电池优化白名单和自启动。'),
      findsOneWidget,
    );
    expect(diagnosticsLoadCount, 1);

    await tester.ensureVisible(find.text('刷新诊断'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('刷新诊断'));
    await tester.pumpAndSettle();

    expect(diagnosticsLoadCount, 2);
    expect(find.text('43'), findsOneWidget);

    await tester.tap(find.text('发送测试通知'));
    await tester.pump();

    expect(sendCount, 1);
    expect(find.byType(SnackBar), findsWidgets);
    expect(
      find.text('已请求系统显示测试通知，请到通知栏确认'),
      findsWidgets,
    );

    final messenger = ScaffoldMessenger.of(
      tester.element(find.text('发送测试通知')),
    );
    messenger.hideCurrentSnackBar();
    await tester.pumpAndSettle();

    testResult = NotificationTestResult.permissionDenied;
    await tester.tap(find.text('发送测试通知'));
    await tester.pump();
    expect(find.text('通知权限未开启，请允许 Allflow 发送通知'), findsWidgets);

    messenger.hideCurrentSnackBar();
    await tester.pumpAndSettle();

    testResult = NotificationTestResult.serviceUnavailable;
    await tester.tap(find.text('发送测试通知'));
    await tester.pump();
    expect(find.text('通知服务不可用，请查看运行日志'), findsWidgets);
  });

  testWidgets('notification diagnostics requests exact alarm permission',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var requestCount = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SettingsPage(
            onRequestExactAlarmPermission: () async {
              requestCount += 1;
              return false;
            },
            loadNotificationDiagnostics: () async {
              return const NotificationDiagnostics(
                notificationsEnabled: true,
                systemPendingCount: 0,
                localFutureReminderCount: 0,
                scheduleModeLabel: 'unavailable',
                exactAlarmRequired: true,
                exactAlarmPermissionGranted: false,
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('通知测试'));
    await tester.pumpAndSettle();

    expect(find.text('精确闹钟权限'), findsOneWidget);
    expect(find.text('未授权'), findsOneWidget);
    expect(find.text('不保证准时'), findsOneWidget);
    expect(find.text('开启精确闹钟权限'), findsOneWidget);

    await tester.ensureVisible(find.text('开启精确闹钟权限'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('开启精确闹钟权限'));
    await tester.pump();

    expect(requestCount, 1);
    expect(find.text('未获得精确闹钟权限，不保证准时'), findsWidgets);
  });

  testWidgets('settings sync diagnostics detail retries sync', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const syncError =
        'SocketException: Failed host lookup for api.allflow.app; check your network connection and try again.';
    var retryCount = 0;
    var diagnosticsLoadCount = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SettingsPage(
            onRetrySync: () async {
              retryCount += 1;
            },
            loadSyncDiagnostics: () async {
              diagnosticsLoadCount += 1;
              return SyncDiagnostics(
                runtimeStatus: const SyncRuntimeStatus.idle(),
                pendingCount: 1 + diagnosticsLoadCount,
                failedCount: 1,
                lastError: syncError,
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('同步诊断'), 120);
    await tester.pump();
    await tester.tap(find.text('同步诊断'));
    await tester.pumpAndSettle();

    expect(find.text('立即重试同步'), findsOneWidget);
    expect(find.text('当前状态'), findsOneWidget);
    expect(find.text('等待同步'), findsOneWidget);
    expect(find.text('待上传'), findsOneWidget);
    expect(find.text('2 条'), findsOneWidget);
    expect(find.text('失败队列'), findsOneWidget);
    expect(find.text('1 条'), findsOneWidget);
    expect(find.text('最近错误'), findsOneWidget);
    expect(find.text(syncError), findsOneWidget);
    final errorText = tester.widget<SelectableText>(
      find.byWidgetPredicate(
        (widget) => widget is SelectableText && widget.data == syncError,
      ),
    );
    expect(errorText.style?.fontSize, 14);
    expect(diagnosticsLoadCount, 1);

    await tester.ensureVisible(find.text('刷新诊断'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('刷新诊断'));
    await tester.pumpAndSettle();

    expect(diagnosticsLoadCount, 2);
    expect(find.text('3 条'), findsOneWidget);

    await tester.tap(find.text('立即重试同步'));
    await tester.pump();

    expect(retryCount, 1);
    expect(diagnosticsLoadCount, 3);
  });

  testWidgets('theme detail updates live and toggles dark back to light',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: ThemeMode.light,
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsPage)),
      listen: false,
    );

    await tester.tap(find.text('应用主题'));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).themeMode, ThemeMode.system);
    expect(_themeModeButton(AppIcons.wb_sunny), findsOneWidget);
    expect(_themeSwitch(tester).value, isTrue);

    await tester.tap(find.byTooltip('深色模式'));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).themeMode, ThemeMode.dark);
    expect(_themeModeButton(AppIcons.dark_mode), findsOneWidget);
    expect(_themeSwitch(tester).value, isFalse);

    await tester.tap(find.byTooltip('浅色模式'));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).themeMode, ThemeMode.light);
    expect(_themeModeButton(AppIcons.wb_sunny), findsOneWidget);

    await tester.tap(find.text('跟随系统'));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).themeMode, ThemeMode.system);
    expect(_themeSwitch(tester).value, isTrue);
  });

  testWidgets('theme detail selects and persists color preset', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsPage)),
      listen: false,
    );

    await tester.tap(find.text('应用主题'));
    await tester.pumpAndSettle();

    for (final preset in AppThemePreset.values) {
      expect(find.text(preset.label), findsNothing);
    }
    expect(
      find.byType(AppColorSwatchButton),
      findsNWidgets(AppThemePreset.values.length),
    );
    _expectStableSwatchSizes(tester);
    expect(_swatchButton(tester, AppThemePreset.blue).selected, isTrue);

    await tester.tap(find.byTooltip('青色'));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).themePreset, AppThemePreset.cyan);
    expect(prefs.getString('settings.theme_preset'), 'cyan');
    _expectStableSwatchSizes(tester);
    expect(_swatchButton(tester, AppThemePreset.cyan).selected, isTrue);
  });
}

Finder _themeModeButton(IconData icon) {
  return find.byWidgetPredicate(
    (widget) => widget is AppIconButton && widget.icon == icon,
  );
}

AppSwitch _themeSwitch(WidgetTester tester) {
  final row = find.widgetWithText(AppActionRow, '跟随系统').last;
  return tester.widget<AppSwitch>(
    find.descendant(of: row, matching: find.byType(AppSwitch)),
  );
}

void _expectStableSwatchSizes(WidgetTester tester) {
  for (var i = 0; i < AppThemePreset.values.length; i += 1) {
    expect(
      tester.getSize(find.byType(AppColorSwatchButton).at(i)),
      const Size.square(AppActionTokens.iconBtnSizeMd),
    );
  }
}

AppColorSwatchButton _swatchButton(
  WidgetTester tester,
  AppThemePreset preset,
) {
  return tester.widget<AppColorSwatchButton>(
    find.byWidgetPredicate(
      (widget) =>
          widget is AppColorSwatchButton && widget.tooltip == preset.label,
    ),
  );
}

class _SlowBoolPreferencesStore extends InMemorySharedPreferencesStore {
  _SlowBoolPreferencesStore() : super.empty();

  final Completer<void> _boolWrites = Completer<void>();

  void completeBoolWrites() {
    if (!_boolWrites.isCompleted) {
      _boolWrites.complete();
    }
  }

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    if (valueType == 'Bool') {
      await _boolWrites.future;
    }
    return super.setValue(valueType, key, value);
  }
}
