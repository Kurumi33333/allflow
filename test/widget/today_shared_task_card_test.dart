import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/shared_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('uses shared card and spacing tokens', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SharedTaskCard(
            task: SharedTask(
              id: 'shared-1',
              title: '小组作业',
              spaceId: 'space-1',
              spaceName: '课程群',
              dueAt: DateTime(2026, 5, 26, 18),
              createdBy: 'user-1',
            ),
            onAdd: () {},
            onIgnore: () {},
          ),
        ),
      ),
    );

    final appCard = tester.widget<AppCard>(find.byType(AppCard));

    expect(
      appCard.margin,
      const EdgeInsets.only(bottom: AppSpacing.md),
    );
    expect(
      appCard.padding,
      const EdgeInsets.all(AppSpacing.cardPaddingLarge),
    );
  });

  testWidgets('marks important shared tasks with meta badge', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SharedTaskCard(
            task: SharedTask(
              id: 'shared-important',
              title: '重要小组作业',
              spaceId: 'space-1',
              spaceName: '课程群',
              dueAt: DateTime(2026, 5, 26, 18),
              createdBy: 'user-1',
              isImportant: true,
            ),
            onAdd: () {},
            onIgnore: () {},
          ),
        ),
      ),
    );

    final importantBadge = tester.widget<AppMetaBadge>(
      find.widgetWithText(AppMetaBadge, '重要'),
    );
    expect(importantBadge.variant, AppMetaBadgeVariant.important);
  });
}
