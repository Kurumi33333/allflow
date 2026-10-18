import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_slidable_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_task_list_section.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_card.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_completed_section.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Finder _hairlineIn(Finder surface) => find.descendant(
      of: surface,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox &&
            widget.height == AppSlidableTokens.hairlineThickness,
      ),
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('renders completed tasks with today completed group style',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 27),
            tasks: [
              Task(
                id: 'done-1',
                userId: 'user-1',
                title: '拉屎',
                courseName: '学习任务',
                dueAt: DateTime(2026, 5, 27, 9),
                isCompleted: true,
              ),
              Task(
                id: 'done-2',
                userId: 'user-1',
                title: '起床',
                courseName: '学习任务',
                dueAt: DateTime(2026, 5, 27, 17),
                isCompleted: true,
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    expect(find.byType(InboxCompletedRow), findsNWidgets(2));
    expect(find.byType(InboxCard), findsNothing);
    expect(find.byType(InboxTaskRow), findsNWidgets(2));
    for (final row in tester.widgetList<InboxTaskRow>(
      find.byType(InboxTaskRow),
    )) {
      expect(
        row.padding,
        const EdgeInsets.symmetric(
          horizontal: InboxTaskRowTokens.rowHorizontalPadding,
          vertical: InboxTaskRowTokens.rowVerticalPadding,
        ),
      );
    }
    final surfaces = find.byKey(AppSlidableTaskRow.surfaceKey);
    expect(surfaces, findsNWidgets(2));
    // Plain list: a hairline in the border token under every row but
    // the last, starting at the title's leading edge (past the checkbox).
    final firstHairline = _hairlineIn(surfaces.first);
    expect(firstHairline, findsOneWidget);
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(
              of: firstHairline,
              matching: find.byType(ColoredBox),
            ),
          )
          .color,
      AppColors.border,
    );
    expect(
      tester.getTopLeft(firstHairline).dx -
          tester.getTopLeft(surfaces.first).dx,
      InboxPageTokens.rowDividerIndent,
    );
    expect(_hairlineIn(surfaces.last), findsNothing);

    await tester.drag(
      find.byType(Slidable).first,
      Offset(
        -AppSlidableTokens.actionPaneWidth(
          1,
          actionWidth: AppSlidableTokens.labeledActionWidth,
        ),
        0,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('删除'), findsOneWidget);
  });

  testWidgets('renders pending tasks with inbox task row style',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 27),
            tasks: [
              Task(
                id: 'pending-1',
                userId: 'user-1',
                title: '交作业',
                courseName: '学习任务',
                dueAt: DateTime(2026, 5, 27, 9),
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    expect(find.byType(InboxTaskRow), findsOneWidget);
    expect(find.byType(InboxCard), findsNothing);
    expect(find.byType(InboxCompletedRow), findsNothing);
    // A lone row has no separator.
    expect(
      _hairlineIn(find.byKey(AppSlidableTaskRow.surfaceKey)),
      findsNothing,
    );
  });

  testWidgets('pending rows can expose send to space action', (tester) async {
    Task? sentTask;
    final task = Task(
      id: 'calendar-send-task',
      userId: 'user-1',
      title: '发送任务',
      dueAt: DateTime(2026, 5, 27, 9),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 27),
            tasks: [task],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
            onTaskSendToSpace: (task) => sentTask = task,
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    await tester.longPress(find.text('发送任务'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('发布到空间'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('发布到空间'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(sentTask, task);
  });

  testWidgets('marks pulled shared tasks in calendar task rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 27),
            tasks: [
              Task(
                id: 'calendar-shared-task',
                userId: 'user-1',
                title: '协同作业',
                dueAt: DateTime(2026, 5, 27, 9),
                sharedTaskId: 'shared-task-1',
                spaceId: 'space-1',
              ),
              Task(
                id: 'calendar-normal-task',
                userId: 'user-1',
                title: '个人作业',
                dueAt: DateTime(2026, 5, 27, 10),
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    expect(find.text('协同任务'), findsOneWidget);
  });

  testWidgets('pending rows show relative day and period time labels',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 27, 12),
            tasks: [
              Task(
                id: 'calendar-today-task',
                userId: 'user-1',
                title: '今天考试',
                dueAt: DateTime(2026, 5, 27, 16),
              ),
              Task(
                id: 'calendar-tomorrow-task',
                userId: 'user-1',
                title: '明天考试',
                dueAt: DateTime(2026, 5, 28, 9),
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    expect(find.text('今天 下午4:00'), findsOneWidget);
    expect(find.text('明天 上午9:00'), findsOneWidget);
    expect(find.text('16:00'), findsNothing);
    expect(find.text('09:00'), findsNothing);
  });

  testWidgets('marks overdue tasks with meta badge in calendar task rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 31),
            tasks: [
              Task(
                id: 'calendar-overdue-task',
                userId: 'user-1',
                title: '逾期作业',
                dueAt: DateTime(2026, 5, 29, 16),
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    final overdueBadge = tester.widget<AppMetaBadge>(
      find.widgetWithText(AppMetaBadge, '已逾期'),
    );
    expect(overdueBadge.variant, AppMetaBadgeVariant.overdue);
    expect(find.text('已逾期 · 1天前'), findsNothing);
    expect(find.text('1天前'), findsOneWidget);
  });

  testWidgets('marks important tasks with meta badge in calendar task rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 31),
            tasks: [
              Task(
                id: 'calendar-important-task',
                userId: 'user-1',
                title: '重要作业',
                dueAt: DateTime(2026, 5, 31, 16),
                isImportant: true,
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    final importantBadge = tester.widget<AppMetaBadge>(
      find.widgetWithText(AppMetaBadge, '重要'),
    );
    expect(importantBadge.variant, AppMetaBadgeVariant.important);
  });

  testWidgets('shows category badge in calendar task rows', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 31),
            tasks: [
              Task(
                id: 'calendar-category-task',
                userId: 'user-1',
                title: '分类作业',
                courseName: '学习',
                dueAt: DateTime(2026, 5, 31, 16),
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    final categoryBadge = tester.widget<AppMetaBadge>(
      find.widgetWithText(AppMetaBadge, '学习'),
    );
    expect(categoryBadge.variant, AppMetaBadgeVariant.category);
  });

  testWidgets('shows analyzing category badge in calendar task rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 31),
            tasks: [
              Task(
                id: 'calendar-analyzing-task',
                userId: 'user-1',
                title: '待分析分类',
                courseName: '学习',
                dueAt: DateTime(2026, 5, 31, 16),
              ),
            ],
            categoryAnalyzingTaskIds: {'calendar-analyzing-task'},
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    final analyzingBadge = tester.widget<AppMetaBadge>(
      find.widgetWithText(AppMetaBadge, '分析中...'),
    );
    expect(analyzingBadge.variant, AppMetaBadgeVariant.analyzing);
    expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    expect(find.widgetWithText(AppMetaBadge, '学习'), findsNothing);
  });

  testWidgets('shows task time before meta badges in calendar task rows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 31),
            tasks: [
              Task(
                id: 'calendar-meta-order-task',
                userId: 'user-1',
                title: '排序作业',
                dueAt: DateTime(2026, 5, 29, 16),
                isImportant: true,
                sharedTaskId: 'shared-task-1',
                spaceId: 'space-1',
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    final timeLeft = tester.getTopLeft(find.text('1天前')).dx;
    final collaborativeLeft = tester.getTopLeft(find.text('协同任务')).dx;
    final overdueLeft = tester.getTopLeft(find.text('已逾期')).dx;
    final importantLeft = tester.getTopLeft(find.text('重要')).dx;

    expect(timeLeft, lessThan(collaborativeLeft));
    expect(collaborativeLeft, lessThan(overdueLeft));
    expect(overdueLeft, lessThan(importantLeft));
  });

  testWidgets('completed calendar task meta badges use muted styling',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 31),
            tasks: [
              Task(
                id: 'calendar-completed-meta-task',
                userId: 'user-1',
                title: '完成作业',
                dueAt: DateTime(2026, 5, 31, 16),
                isImportant: true,
                isCompleted: true,
                sharedTaskId: 'shared-task-1',
                spaceId: 'space-1',
                completedAt: DateTime(2026, 5, 31, 17),
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    final row = tester.widget<InboxTaskRow>(find.byType(InboxTaskRow));
    expect(row.metaBadgeMuted, isTrue);
    final importantBadge = tester.widget<AppMetaBadge>(
      find.widgetWithText(AppMetaBadge, '重要'),
    );
    expect(importantBadge.variant, AppMetaBadgeVariant.muted);
  });

  testWidgets('insets the grouped card while rows span it edge to edge',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 27),
            horizontalInset: AppSpacing.pageHorizontal,
            tasks: [
              Task(
                id: 'pending-full-width',
                userId: 'user-1',
                title: '考试',
                dueAt: DateTime(2026, 5, 27, 16),
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    final screenWidth = tester.getSize(find.byType(Scaffold)).width;
    expect(
      tester.getSize(find.byType(Slidable)).width,
      screenWidth - AppSpacing.pageHorizontal * 2,
    );
    expect(
      tester.getTopLeft(find.byKey(AppSlidableTaskRow.surfaceKey)).dx,
      AppSpacing.pageHorizontal,
    );
  });

  testWidgets(
      'shared calendar rows open their space task without local actions',
      (tester) async {
    SharedTask? openedTask;
    final sharedTask = SharedTask(
      id: 'calendar-shared-task',
      title: '空间汇报',
      spaceId: 'space-1',
      spaceName: '项目组',
      dueAt: DateTime(2026, 5, 27, 16),
      createdBy: 'owner-id',
      assigneeId: 'current-user',
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 27),
            tasks: const [],
            sharedTasks: [sharedTask],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
            onSharedTaskTap: (task) => openedTask = task,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('空间汇报'), findsOneWidget);
    expect(find.textContaining('项目组'), findsOneWidget);
    expect(find.byType(AppSlidableTaskRow), findsNothing);
    await tester.tap(find.text('空间汇报'));

    expect(openedTask?.id, sharedTask.id);
    expect(tester.takeException(), isNull);
  });
}
