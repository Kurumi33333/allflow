import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_slidable_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_card.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/app_motion_reveal.dart';
import 'package:allflow/shared/widgets/app_task_list_motion_item.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:motor/motor.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('load more uses shared button and expands completed tasks',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final completedTasks = List.generate(
      6,
      (index) => Task(
        id: 'completed-$index',
        userId: 'user-1',
        title: '已完成任务$index',
        dueAt: now.subtract(Duration(days: index)),
        isCompleted: true,
        status: TaskStatus.completed,
        completedAt: now.subtract(Duration(hours: index)),
        updatedAt: now.subtract(Duration(hours: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
                pending: const [],
                completed: completedTasks,
                now: now,
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppMotionReveal), findsWidgets);
    expect(find.byType(AppTaskListMotionItem), findsWidgets);
    expect(find.text('查看更多'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('查看更多'), findsOneWidget);
    expect(find.text('已完成任务5'), findsNothing);
    expect(find.text('更早'), findsNothing);
    expect(find.byType(SliverMainAxisGroup), findsOneWidget);
    for (final item in tester.widgetList<AppTaskListMotionItem>(
      find.byType(AppTaskListMotionItem),
    )) {
      expect(item.animate, false);
    }

    await tester.tap(find.text('查看更多'));
    await tester.pumpAndSettle();

    expect(find.text('已完成任务5'), findsOneWidget);
  });

  testWidgets('completed list uses divider rows while keeping slide actions',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final task = Task(
      id: 'completed-contained',
      userId: 'user-1',
      title: '容器里的任务',
      dueAt: now,
      isCompleted: true,
      status: TaskStatus.completed,
      completedAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
                pending: const [],
                completed: [task],
                now: now,
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(InboxCard), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('completed-diff-list')),
        matching: find.byType(Slidable),
      ),
      findsOneWidget,
    );
    final surface = tester.widget<Container>(
      find.byKey(AppSlidableTaskRow.surfaceKey),
    );
    final decoration = surface.decoration;
    expect(decoration, isA<BoxDecoration>());
    final boxDecoration = decoration! as BoxDecoration;
    expect(boxDecoration.color, Colors.transparent);
    expect(boxDecoration.border?.bottom.color, AppColors.divider);
    expect(boxDecoration.border?.top, BorderSide.none);
    final row = tester.widget<InboxTaskRow>(find.byType(InboxTaskRow));
    expect(
      row.padding,
      const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs2,
        vertical: AppSpacing.sm,
      ),
    );

    await tester.drag(
      find.byType(Slidable),
      Offset(-AppSlidableTokens.actionPaneWidth(2), 0),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppSlideCapsuleAction), findsWidgets);
    expect(find.bySemanticsLabel('编辑'), findsOneWidget);
    expect(find.bySemanticsLabel('删除'), findsOneWidget);
  });

  testWidgets('task rows keep surfaces inset while slidable stays full width',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final task = Task(
      id: 'pending-full-width',
      userId: 'user-1',
      title: '全宽侧滑',
      dueAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
                pending: [task],
                completed: const [],
                now: now,
                horizontalInset: AppSpacing.pageHorizontal,
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final screenWidth = tester.getSize(find.byType(Scaffold)).width;
    expect(tester.getSize(find.byType(Slidable)).width, screenWidth);
    expect(
      tester.getTopLeft(find.byKey(AppSlidableTaskRow.surfaceKey)).dx,
      AppSpacing.pageHorizontal,
    );
  });

  testWidgets('slide actions align to inset task surface edge', (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final task = Task(
      id: 'pending-action-edge',
      userId: 'user-1',
      title: '贴边侧滑',
      dueAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
                pending: [task],
                completed: const [],
                now: now,
                horizontalInset: AppSpacing.pageHorizontal,
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(Slidable),
      Offset(-AppSlidableTokens.actionPaneWidth(2), 0),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.bySemanticsLabel('编辑')).dx,
      closeTo(
        tester.getTopRight(find.byKey(AppSlidableTaskRow.surfaceKey)).dx +
            AppSlidableTokens.capsuleGap,
        0.1,
      ),
    );
  });

  testWidgets('start slide action aligns to inset task surface edge',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final task = Task(
      id: 'pending-start-action-edge',
      userId: 'user-1',
      title: '左侧贴边',
      dueAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
                pending: [task],
                completed: const [],
                now: now,
                horizontalInset: AppSpacing.pageHorizontal,
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(Slidable),
      Offset(AppSlidableTokens.actionPaneWidth(1), 0),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopRight(find.bySemanticsLabel('完成')).dx,
      closeTo(
        tester.getTopLeft(find.byKey(AppSlidableTaskRow.surfaceKey)).dx -
            AppSlidableTokens.capsuleGap,
        0.1,
      ),
    );
    expect(
      tester.getSize(find.bySemanticsLabel('完成')).width,
      AppSlidableTokens.capsuleHeight,
    );
  });

  testWidgets('pending tasks render as one flat list without bucket headings',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = <Task>[
      Task(
        id: 'later',
        userId: 'user-1',
        title: '之后任务',
        dueAt: DateTime(2026, 5, 31, 10),
      ),
      Task(
        id: 'today',
        userId: 'user-1',
        title: '今天任务',
        dueAt: DateTime(2026, 5, 29, 9),
      ),
      Task(
        id: 'overdue',
        userId: 'user-1',
        title: '逾期任务',
        dueAt: DateTime(2026, 5, 28, 11),
      ),
    ]..sort((a, b) => a.dueAt.compareTo(b.dueAt));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
                pending: pendingTasks,
                completed: const [],
                now: now,
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('逾期'), findsNothing);
    expect(find.text('今天'), findsNothing);
    expect(find.text('明天'), findsNothing);
    expect(find.text('之后'), findsNothing);

    final titles = tester.widgetList<Text>(
      find.descendant(
        of: find.byType(InboxTasksSection),
        matching: find.byType(Text),
      ),
    );
    final textValues =
        titles.map((item) => item.data).whereType<String>().toList();
    final overdueIndex = textValues.indexOf('逾期任务');
    final todayIndex = textValues.indexOf('今天任务');
    final laterIndex = textValues.indexOf('之后任务');
    expect(overdueIndex, greaterThanOrEqualTo(0));
    expect(todayIndex, greaterThan(overdueIndex));
    expect(laterIndex, greaterThan(todayIndex));
    final motionItems = tester.widgetList<AppTaskListMotionItem>(
      find.byType(AppTaskListMotionItem),
    );
    expect(motionItems.length, 3);
    for (final item in motionItems) {
      expect(item.animate, false);
    }
    final pendingSurface = tester.widget<Container>(
      find.byKey(AppSlidableTaskRow.surfaceKey).first,
    );
    final pendingDecoration = pendingSurface.decoration;
    expect(pendingDecoration, isA<ShapeDecoration>());
    final shapeDecoration = pendingDecoration! as ShapeDecoration;
    expect(shapeDecoration.color, AppColors.surfaceRaised);
    expect(shapeDecoration.shape, isA<SmoothRectangleBorder>());
  });

  testWidgets('inbox rows use readable dark text colors', (tester) async {
    final now = DateTime(2026, 6, 8, 12);
    final pending = Task(
      id: 'pending-dark-text',
      userId: 'user-1',
      title: '交作业',
      dueAt: now,
    );
    final completed = Task(
      id: 'completed-dark-text',
      userId: 'user-1',
      title: '进行讲座',
      dueAt: now,
      isCompleted: true,
      status: TaskStatus.completed,
      completedAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
                pending: [pending],
                completed: [completed],
                now: now,
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pendingTitle = tester.widget<Text>(find.text('交作业'));
    final completedTitle = tester.widget<Text>(find.text('进行讲座'));
    final completedCount = tester.widget<Text>(find.text('1'));

    expect(pendingTitle.style?.color, AppColors.darkTextPrimary);
    expect(completedTitle.style?.color, AppColors.darkTextSecondary);
    expect(completedCount.style?.color, AppColors.darkTextTertiary);
  });

  testWidgets('checkbox checkmark animates through motor progress',
      (tester) async {
    var checked = false;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return TextButton(
              onPressed: () => setState(() => checked = !checked),
              child: InboxTaskCheckbox(checked: checked),
            );
          },
        ),
      ),
    );

    await tester.tap(find.byType(TextButton));
    await tester.pump();

    expect(find.byType(InboxTaskCheckbox), findsOneWidget);
    expect(find.byType(SingleMotionBuilder), findsOneWidget);
  });

  testWidgets('complete tap animates only moved task, not existing completed',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final task = Task(
      id: 'pending-transition',
      userId: 'user-1',
      title: '提交实验报告',
      dueAt: now,
    );
    final existingCompleted = Task(
      id: 'existing-completed',
      userId: 'user-1',
      title: '已完成旧任务',
      dueAt: now,
      isCompleted: true,
      status: TaskStatus.completed,
      completedAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _InboxTasksSectionToggleHarness(
            initialPending: [task],
            initialCompleted: [existingCompleted],
            now: now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('标记为已完成'));
    await tester.pump();

    final items = tester.widgetList<AppTaskListMotionItem>(
      find.byType(AppTaskListMotionItem),
    );
    expect(items.any((item) => !item.visible && !item.fade), true);
    expect(find.byKey(const ValueKey('diff-pending-transition-true')),
        findsOneWidget);
    final existingCompletedMotion = tester.widget<AppTaskListMotionItem>(
      find.byKey(const ValueKey('diff-existing-completed-false')),
    );
    expect(existingCompletedMotion.animate, false);
  });

  testWidgets('undo complete animates only moved task, not existing pending',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final task = Task(
      id: 'completed-transition',
      userId: 'user-1',
      title: '复盘错题',
      dueAt: now,
      isCompleted: true,
      status: TaskStatus.completed,
      completedAt: now,
    );
    final existingPending = Task(
      id: 'existing-pending',
      userId: 'user-1',
      title: '未完成旧任务',
      dueAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _InboxTasksSectionToggleHarness(
            initialPending: [existingPending],
            initialCompleted: [task],
            now: now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('标记为未完成'));
    await tester.pump();

    final items = tester.widgetList<AppTaskListMotionItem>(
      find.byType(AppTaskListMotionItem),
    );
    expect(items.any((item) => !item.visible && !item.fade), true);
    expect(find.byKey(const ValueKey('diff-completed-transition-true')),
        findsOneWidget);
    final existingPendingMotion = tester.widget<AppTaskListMotionItem>(
      find.byKey(const ValueKey('diff-existing-pending-false')),
    );
    expect(existingPendingMotion.animate, false);
  });

  testWidgets('undo last completed task does not set state during build',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final task = Task(
      id: 'last-completed',
      userId: 'user-1',
      title: '最后一条',
      dueAt: now,
      isCompleted: true,
      status: TaskStatus.completed,
      completedAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _InboxTasksSectionToggleHarness(
            initialPending: const [],
            initialCompleted: [task],
            now: now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('标记为未完成'));
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion commits complete tap without transition delay',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    var completeTapCount = 0;
    final task = Task(
      id: 'reduced-transition',
      userId: 'user-1',
      title: '无障碍动效',
      dueAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(accessibleNavigation: true),
          child: Scaffold(
            body: CustomScrollView(
              slivers: [
                InboxTasksSection(
                  pending: [task],
                  completed: const [],
                  now: now,
                  onTaskOpen: (_) {},
                  onTaskComplete: (_, __) => completeTapCount += 1,
                  onTaskDelete: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('标记为已完成'));
    await tester.pump();

    expect(completeTapCount, 1);
  });
}

class _InboxTasksSectionToggleHarness extends StatefulWidget {
  const _InboxTasksSectionToggleHarness({
    required this.initialPending,
    required this.initialCompleted,
    required this.now,
  });

  final List<Task> initialPending;
  final List<Task> initialCompleted;
  final DateTime now;

  @override
  State<_InboxTasksSectionToggleHarness> createState() =>
      _InboxTasksSectionToggleHarnessState();
}

class _InboxTasksSectionToggleHarnessState
    extends State<_InboxTasksSectionToggleHarness> {
  late List<Task> _pending;
  late List<Task> _completed;

  @override
  void initState() {
    super.initState();
    _pending = [...widget.initialPending];
    _completed = [...widget.initialCompleted];
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        InboxTasksSection(
          pending: _pending,
          completed: _completed,
          now: widget.now,
          onTaskOpen: (_) {},
          onTaskComplete: (task, _) => _toggleComplete(task),
          onTaskDelete: (_) {},
        ),
      ],
    );
  }

  void _toggleComplete(Task task) {
    setState(() {
      if (task.isCompleted) {
        _completed = [
          for (final item in _completed)
            if (item.id != task.id) item,
        ];
        _pending = [
          task.copyWith(isCompleted: false, status: TaskStatus.pending),
          ..._pending,
        ];
      } else {
        _pending = [
          for (final item in _pending)
            if (item.id != task.id) item,
        ];
        _completed = [
          task.copyWith(isCompleted: true, status: TaskStatus.completed),
          ..._completed,
        ];
      }
    });
  }
}
