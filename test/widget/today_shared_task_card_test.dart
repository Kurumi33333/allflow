import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/shared_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/core/theme/app_colors.dart';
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

    final decorated = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(SharedTaskCard),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final decoration = decorated.decoration as ShapeDecoration;
    final colors = AppColors.of(tester.element(find.byType(SharedTaskCard)));

    expect(decoration.color, colors.surfaceRaised);
    expect(decoration.shadows, isNull);
    final outerPadding = tester.widget<Padding>(
      find
          .descendant(
            of: find.byType(SharedTaskCard),
            matching: find.byType(Padding),
          )
          .first,
    );
    expect(
      outerPadding.padding,
      const EdgeInsets.only(bottom: AppSpacing.md3),
    );
  });

  testWidgets('shows the task publisher once', (tester) async {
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
              postedBy: '张三',
            ),
            onAdd: () {},
            onIgnore: () {},
          ),
        ),
      ),
    );

    expect(find.text('发布者：张三'), findsOneWidget);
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

  testWidgets('completed unassigned task uses neutral completion copy',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SharedTaskCard(
            task: SharedTask(
              id: 'shared-completed',
              title: '小组作业',
              spaceId: 'space-1',
              spaceName: '课程群',
              dueAt: DateTime(2026, 5, 26, 18),
              createdBy: 'user-1',
              status: SharedTaskStatus.completed,
            ),
            onAdd: () {},
            onIgnore: () {},
          ),
        ),
      ),
    );

    expect(find.text('此任务已标记完成'), findsOneWidget);
  });

  testWidgets('shared task details are readable without edit permission',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SharedTaskCard(
              task: SharedTask(
                id: 'shared-details',
                title: '准备小组汇报',
                spaceId: 'space-1',
                spaceName: '课程群',
                dueAt: DateTime(2026, 10, 14, 18),
                createdBy: 'user-1',
                note: '周三前完成初稿',
                sourceText: '老师安排了小组汇报',
              ),
              onAdd: () {},
              onIgnore: () {},
              canManage: false,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('查看任务说明'));
    await tester.pumpAndSettle();

    expect(find.text('周三前完成初稿'), findsOneWidget);
    expect(find.text('老师安排了小组汇报'), findsOneWidget);
    expect(find.text('编辑任务'), findsNothing);
  });

  testWidgets('shared task details respect source visibility', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SharedTaskCard(
              task: SharedTask(
                id: 'shared-hidden-source',
                title: '准备小组汇报',
                spaceId: 'space-1',
                spaceName: '课程群',
                dueAt: DateTime(2026, 10, 14, 18),
                createdBy: 'user-1',
                note: '周三前完成初稿',
                sourceText: '不可见的原始文本',
                sourceVisible: false,
              ),
              onAdd: () {},
              onIgnore: () {},
              canManage: false,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('查看任务说明'));
    await tester.pumpAndSettle();

    expect(find.text('备注'), findsOneWidget);
    expect(find.text('周三前完成初稿'), findsOneWidget);
    expect(find.text('来源文本'), findsNothing);
    expect(find.text('不可见的原始文本'), findsNothing);
  });
}
