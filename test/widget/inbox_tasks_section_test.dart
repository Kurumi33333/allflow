import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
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
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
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
                completed: const [],
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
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
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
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
                completed: const [],
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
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
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
                now: DateTime(2026, 5, 31),
                pending: [
                  Task(
                    id: 'inbox-overdue-task',
                    userId: 'user-1',
                    title: '逾期作业',
                    dueAt: DateTime(2026, 5, 29, 16),
                  ),
                ],
                completed: const [],
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final overdueBadge = tester.widget<AppMetaBadge>(
      find.widgetWithText(AppMetaBadge, '已逾期'),
    );
    expect(overdueBadge.variant, AppMetaBadgeVariant.overdue);
    expect(find.text('已逾期 · 5月29日 下午4:00'), findsNothing);
    expect(find.text('5月29日 下午4:00'), findsOneWidget);
  });

  testWidgets('marks important tasks with meta badge in inbox task rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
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
                completed: const [],
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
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

  testWidgets('shows task time before meta badges in inbox task rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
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
                completed: const [],
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final timeLeft = tester.getTopLeft(find.text('5月29日 下午4:00')).dx;
    final collaborativeLeft = tester.getTopLeft(find.text('协同任务')).dx;
    final overdueLeft = tester.getTopLeft(find.text('已逾期')).dx;
    final importantLeft = tester.getTopLeft(find.text('重要')).dx;

    expect(timeLeft, lessThan(collaborativeLeft));
    expect(collaborativeLeft, lessThan(overdueLeft));
    expect(overdueLeft, lessThan(importantLeft));
  });

  testWidgets('completed task meta badges use muted styling', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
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
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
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
