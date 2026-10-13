import 'dart:convert';

import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/theme/app_theme_preset.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_ai_privacy_section.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/services/ai/ai_parse_cache_repository.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('AI privacy page explains data flow and clears only local cache',
      (tester) async {
    final cache = AiParseCacheRepository(db);
    final cacheKey = AiParseCacheRepository.cacheKey(
      sourceText: '明天交数学作业',
      currentDate: DateTime(2026, 6, 17),
      parserVersion: 1,
    );
    await cache.put(
      inputHash: cacheKey,
      sourceText: '明天交数学作业',
      resultJson: jsonEncode({'tasks': []}),
      model: 'deepseek-v4-flash',
      parserVersion: 1,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) => Scaffold(
              body: SingleChildScrollView(
                child: SettingsAiPrivacySection(
                  isDark: false,
                  l10n: AppLocalizations.of(context)!,
                  state: SettingsState(
                    themeMode: ThemeMode.system,
                    themePreset: AppThemePreset.blue,
                    dailySummaryEnabled: true,
                    dailySummaryTime: const TimeOfDay(hour: 8, minute: 0),
                    saveSourceText: false,
                    reduceMotion: false,
                    highRefreshRate: true,
                    displayName: '用户',
                    email: 'user@example.com',
                    reminderLeadMinutes: const [0],
                  ),
                  isSaving: false,
                  onSaveSourceTextChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('保存原文到任务'), findsOneWidget);
    await tester.tap(find.text('AI 解析隐私'));
    await tester.pumpAndSettle();

    expect(find.text('解析时会发送什么'), findsOneWidget);
    expect(find.text('服务提供方'), findsOneWidget);
    expect(find.text('DeepSeek'), findsOneWidget);
    expect(find.text('本机解析缓存'), findsOneWidget);
    expect(find.textContaining('100 条文字解析'), findsOneWidget);

    await tester.tap(find.text('清除本机解析缓存'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(AppButton, '取消'),
      ),
    );
    await tester.pumpAndSettle();
    expect(await cache.get(cacheKey), isNotNull);

    await tester.tap(find.text('清除本机解析缓存'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(AppButton, '清除'),
      ),
    );
    await tester.pumpAndSettle();

    expect(await cache.get(cacheKey), isNull);
    expect(find.text('本机解析缓存已清除'), findsOneWidget);
  });
}
