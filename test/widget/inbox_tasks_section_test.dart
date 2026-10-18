import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('marks pulled shared tasks in inbox task rows', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                now: DateTime(2026, 5, 31),
                pending: [
                  Task(
                    id: 'inbox-shared-task',
                    userId: 'user-1',
                    title: '协同作业',
                    dueAt: DateTime(2026, 5, 31, 16),
                    sharedTaskId: 'shared-task-1',
                    spaceId: 'space-1',
                  ),
                  Task(
                    id: 'inbox-normal-task',
                    userId: 'user-1',
                    title: '个人作业',
                    dueAt: DateTime(2026, 5, 31, 18),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('协同任务'), findsOneWidget);
  });

  testWidgets('pending rows show relative day and period time labels',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                now: DateTime(2026, 5, 31, 12),
                pending: [
                  Task(
                    id: 'inbox-today-task',
                    userId: 'user-1',
                    title: '今天作业',
                    dueAt: DateTime(2026, 5, 31, 16),
                  ),
                  Task(
                    id: 'inbox-tomorrow-task',
                    userId: 'user-1',
                    title: '明天作业',
                    dueAt: DateTime(2026, 6, 1, 9),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('今天 下午4:00'), findsOneWidget);
    expect(find.text('明天 上午9:00'), findsOneWidget);
    expect(find.text('16:00'), findsNothing);
    expect(find.text('09:00'), findsNothing);
  });

  testWidgets('marks overdue tasks with meta badge in inbox task rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                now: DateTime(2026, 5, 31),
                pending: [
                  Task(
                    id: 'inbox-overdue-task',
                    userId: 'user-1',
                    title: '逾期作业',
                    dueAt: DateTime(2026, 5, 29, 16),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    // 逾期已由分组标题和红色时间表达，行内不再重复显示徽标。
    expect(find.widgetWithText(AppMetaBadge, '已逾期'), findsNothing);
    expect(find.text('已逾期 · 1天前'), findsNothing);
    expect(find.text('1天前'), findsOneWidget);
  });

  testWidgets('marks important tasks with meta badge in inbox task rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                now: DateTime(2026, 5, 31),
                pending: [
                  Task(
                    id: 'inbox-important-task',
                    userId: 'user-1',
                    title: '重要作业',
                    dueAt: DateTime(2026, 5, 31, 16),
                    isImportant: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final importantBadge = tester.widget<AppMetaBadge>(
      find.widgetWithText(AppMetaBadge, '重要'),
    );
    expect(importantBadge.variant, AppMetaBadgeVariant.important);
  });

  testWidgets('shows category badge in inbox task rows', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                now: DateTime(2026, 5, 31),
                pending: [
                  Task(
                    id: 'inbox-category-task',
                    userId: 'user-1',
                    title: '分类作业',
                    courseName: '学习',
                    dueAt: DateTime(2026, 5, 31, 16),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final categoryBadge = tester.widget<AppMetaBadge>(
      find.widgetWithText(AppMetaBadge, '学习'),
    );
    expect(categoryBadge.variant, AppMetaBadgeVariant.category);
  });

  testWidgets('shows analyzing category badge in inbox task rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                now: DateTime(2026, 5, 31),
                pending: [
                  Task(
                    id: 'inbox-analyzing-task',
                    userId: 'user-1',
                    title: '待分析分类',
                    courseName: '学习',
                    dueAt: DateTime(2026, 5, 31, 16),
                  ),
                ],
                categoryAnalyzingTaskIds: {'inbox-analyzing-task'},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final analyzingBadge = tester.widget<AppMetaBadge>(
      find.widgetWithText(AppMetaBadge, '分析中...'),
    );
    expect(analyzingBadge.variant, AppMetaBadgeVariant.analyzing);
    expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    expect(find.widgetWithText(AppMetaBadge, '学习'), findsNothing);
  });

  testWidgets('shows task time before meta badges in inbox task rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                now: DateTime(2026, 5, 31),
                pending: [
                  Task(
                    id: 'inbox-meta-order-task',
                    userId: 'user-1',
                    title: '排序作业',
                    dueAt: DateTime(2026, 5, 29, 16),
                    isImportant: true,
                    sharedTaskId: 'shared-task-1',
                    spaceId: 'space-1',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final timeLeft = tester.getTopLeft(find.text('1天前')).dx;
    final collaborativeLeft = tester.getTopLeft(find.text('协同任务')).dx;
    final importantLeft = tester.getTopLeft(find.text('重要')).dx;

    expect(timeLeft, lessThan(collaborativeLeft));
    expect(collaborativeLeft, lessThan(importantLeft));
  });

  testWidgets('completed task meta badges use muted styling', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                now: DateTime(2026, 5, 31),
                pending: const [],
                completed: [
                  Task(
                    id: 'inbox-completed-meta-task',
                    userId: 'user-1',
                    title: '完成作业',
                    dueAt: DateTime(2026, 5, 31, 16),
                    isImportant: true,
                    sharedTaskId: 'shared-task-1',
                    spaceId: 'space-1',
                    completedAt: DateTime(2026, 5, 31, 17),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final row = tester.widget<InboxTaskRow>(find.byType(InboxTaskRow));
    expect(row.metaBadgeMuted, isTrue);
    final importantBadge = tester.widget<AppMetaBadge>(
      find.widgetWithText(AppMetaBadge, '重要'),
    );
    expect(importantBadge.variant, AppMetaBadgeVariant.muted);
  });
}

InboxTasksSection _buildInboxTasksSection({
  required DateTime now,
  List<Task> pending = const [],
  List<Task> completed = const [],
  Set<String> categoryAnalyzingTaskIds = const {},
}) {
  final buckets = partitionInboxTasks(pending, now);
  return InboxTasksSection(
    pendingGroups: buckets.pendingGroups,
    pendingCount: buckets.pendingCount,
    todayPendingCount: buckets.todayPendingCount,
    overduePendingCount: buckets.overduePendingCount,
    completed: completed,
    now: now,
    emptyMessage: '暂无待办',
    categoryAnalyzingTaskIds: categoryAnalyzingTaskIds,
    onTaskOpen: (_) {},
    onTaskComplete: (_, __) {},
    onTaskDelete: (_) {},
  );
}
