import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_slidable_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_stack_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_card.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/app_diff_task_list_motion.dart';
import 'package:allflow/shared/widgets/app_motion_reveal.dart';
import 'package:allflow/shared/widgets/app_stacked_task_list.dart';
import 'package:allflow/shared/widgets/app_stacked_task_list_layout.dart';
import 'package:allflow/shared/widgets/app_task_list_motion_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:motor/motor.dart';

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
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                completed: completedTasks,
                now: now,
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
    expect(
      find.byType(AppDiffTaskSliverListMotion<Task>),
      findsOneWidget,
    );
    for (final item in tester.widgetList<AppTaskListMotionItem>(
      find.byType(AppTaskListMotionItem),
    )) {
      expect(item.animate, false);
    }

    await tester.tap(find.text('查看更多'));
    await tester.pumpAndSettle();

    expect(find.text('已完成任务5'), findsOneWidget);
  });

  testWidgets('completed section defaults collapsed when pending exists',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pending = Task(
      id: 'pending-with-completed',
      userId: 'user-1',
      title: '待处理任务',
      dueAt: now,
    );
    final completed = Task(
      id: 'completed-collapsed',
      userId: 'user-1',
      title: '默认收起任务',
      dueAt: now,
      isCompleted: true,
      status: TaskStatus.completed,
      completedAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: [pending],
                completed: [completed],
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('待处理任务'), findsOneWidget);
    expect(find.text('已完成'), findsOneWidget);
    expect(find.text('默认收起任务'), findsNothing);

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();

    expect(find.text('默认收起任务'), findsOneWidget);
  });

  testWidgets('completed section collapse keeps rows for exit motion',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final completedTasks = List.generate(
      2,
      (index) => Task(
        id: 'smooth-collapse-completed-$index',
        userId: 'user-1',
        title: '平滑收起任务$index',
        dueAt: now.subtract(Duration(days: index)),
        isCompleted: true,
        status: TaskStatus.completed,
        completedAt: now.subtract(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                completed: completedTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('平滑收起任务0'), findsOneWidget);

    await tester.tap(find.text('${completedTasks.length}'));
    await tester.pump();

    final outgoingKey = const ValueKey('diff-smooth-collapse-completed-0');
    expect(find.byKey(outgoingKey), findsOneWidget);
    final outgoingItem =
        tester.widget<AppTaskListMotionItem>(find.byKey(outgoingKey));
    expect(outgoingItem.visible, false);
    expect(find.text('平滑收起任务0'), findsOneWidget);

    await tester.pump(AppMotion.taskStateFade);
    await tester.pump();

    expect(find.byKey(outgoingKey), findsNothing);
    expect(find.text('平滑收起任务0'), findsNothing);
  });

  testWidgets('empty inbox shows quiet minimal empty state', (tester) async {
    final now = DateTime(2026, 5, 29, 12);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                now: now,
                emptyMessage: '暂无待办',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('暂无待办'), findsOneWidget);
    expect(find.text('没有找到相关任务'), findsNothing);
    expect(find.text('已完成'), findsNothing);
  });

  testWidgets('empty search result uses search empty message', (tester) async {
    final now = DateTime(2026, 5, 29, 12);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                now: now,
                emptyMessage: '没有找到相关任务',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('没有找到相关任务'), findsOneWidget);
    expect(find.text('暂无待办'), findsNothing);
  });

  testWidgets('completed list omits bottom divider on the last row',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final firstTask = Task(
      id: 'completed-first',
      userId: 'user-1',
      title: '第一条完成任务',
      dueAt: now,
      isCompleted: true,
      status: TaskStatus.completed,
      completedAt: now,
    );
    final lastTask = Task(
      id: 'completed-last',
      userId: 'user-1',
      title: '最后一条完成任务',
      dueAt: now,
      isCompleted: true,
      status: TaskStatus.completed,
      completedAt: now.subtract(const Duration(minutes: 1)),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                completed: [firstTask, lastTask],
                now: now,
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
      findsNWidgets(2),
    );
    final surfaces = find.byKey(AppSlidableTaskRow.surfaceKey);
    expect(surfaces, findsNWidgets(2));
    // Plain list: a 0.5px hairline in the border token under every row but the
    // last, starting at the title's leading edge (past the checkbox).
    final firstHairline = _hairlineIn(surfaces.first);
    expect(firstHairline, findsOneWidget);
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(
                of: firstHairline, matching: find.byType(ColoredBox)),
          )
          .color,
      AppColors.border,
    );
    expect(tester.getSize(firstHairline).height,
        AppSlidableTokens.hairlineThickness);
    expect(
      tester.getTopLeft(firstHairline).dx -
          tester.getTopLeft(surfaces.first).dx,
      InboxPageTokens.rowDividerIndent,
    );
    expect(
      tester.getTopRight(firstHairline).dx,
      tester.getTopRight(surfaces.first).dx,
    );
    expect(_hairlineIn(surfaces.last), findsNothing);
    final row = tester.widget<InboxTaskRow>(find.byType(InboxTaskRow).first);
    expect(
      row.padding,
      const EdgeInsets.symmetric(
        horizontal: InboxTaskRowTokens.rowHorizontalPadding,
        vertical: InboxTaskRowTokens.rowVerticalPadding,
      ),
    );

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

    expect(find.byType(AppSlideCapsuleAction), findsWidgets);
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
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: [task],
                now: now,
                horizontalInset: AppSpacing.pageHorizontal,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Pending rows sit directly on the page canvas (plain list): the Slidable
    // and the row surface both span the content width, no extra card inset.
    final screenWidth = tester.getSize(find.byType(Scaffold)).width;
    expect(
      tester.getSize(find.byType(Slidable)).width,
      screenWidth - AppSpacing.pageHorizontal * 2,
    );
    expect(
      tester.getTopLeft(find.byType(Slidable)).dx,
      AppSpacing.pageHorizontal,
    );
    expect(
      tester.getTopLeft(find.byKey(AppSlidableTaskRow.surfaceKey)).dx,
      AppSpacing.pageHorizontal,
    );
    expect(
      tester.getSize(find.byKey(AppSlidableTaskRow.surfaceKey)).width,
      screenWidth - AppSpacing.pageHorizontal * 2,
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
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: [task],
                now: now,
                horizontalInset: AppSpacing.pageHorizontal,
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
            AppSlidableTokens.capsuleGap +
            AppSlidableTokens.actionShadowOutset,
        0.1,
      ),
    );
  });

  testWidgets('start slide action aligns to inset task surface edge',
      (tester) async {
    // Task rows no longer expose start actions (completion is the checkbox),
    // so the start lane alignment is exercised on the shared action row.
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SlidableAutoCloseBehavior(
            child: AppSlidableActionRow(
              horizontalSurfaceInset: AppSpacing.pageHorizontal,
              startActions: [
                AppSlidableAction(
                  icon: Icons.check_rounded,
                  label: '完成',
                  backgroundColor: AppColors.success,
                  onPressed: () {},
                ),
              ],
              child: const ListTile(title: Text('左侧贴边')),
            ),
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
            AppSlidableTokens.capsuleGap -
            AppSlidableTokens.actionShadowOutset,
        0.1,
      ),
    );
    expect(
      tester.getSize(find.bySemanticsLabel('完成')).width,
      AppSlidableTokens.capsuleHeight,
    );
  });

  testWidgets('pending task rows have no start action to swipe right',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final task = Task(
      id: 'pending-no-start-action',
      userId: 'user-1',
      title: '无左滑操作',
      dueAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(pending: [task], now: now),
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

    expect(find.byType(AppSlideCapsuleAction), findsNothing);
  });

  testWidgets('pending tasks render lightweight time bucket headings',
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
        id: 'tomorrow',
        userId: 'user-1',
        title: '明天任务',
        dueAt: DateTime(2026, 5, 30, 9),
      ),
      Task(
        id: 'today',
        userId: 'user-1',
        title: '今天任务',
        dueAt: DateTime(2026, 5, 29, 13),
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
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('逾期 1'), findsOneWidget);
    expect(find.text('今天 1'), findsOneWidget);
    expect(find.text('明天 1'), findsOneWidget);
    expect(find.text('之后 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('inbox-pending-group-overdue')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('inbox-pending-group-today')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('inbox-pending-group-tomorrow')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('inbox-pending-group-later')),
        findsOneWidget);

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
    final overdueHeadingIndex = textValues.indexOf('逾期 1');
    final todayHeadingIndex = textValues.indexOf('今天 1');
    final tomorrowHeadingIndex = textValues.indexOf('明天 1');
    final laterHeadingIndex = textValues.indexOf('之后 1');
    final tomorrowIndex = textValues.indexOf('明天任务');
    expect(overdueHeadingIndex, lessThan(overdueIndex));
    expect(todayHeadingIndex, lessThan(todayIndex));
    expect(tomorrowHeadingIndex, lessThan(tomorrowIndex));
    expect(laterHeadingIndex, lessThan(laterIndex));
    expect(overdueIndex, greaterThanOrEqualTo(0));
    expect(todayIndex, greaterThan(overdueIndex));
    expect(tomorrowIndex, greaterThan(todayIndex));
    expect(laterIndex, greaterThan(tomorrowIndex));
    final motionItems = tester.widgetList<AppTaskListMotionItem>(
      find.byType(AppTaskListMotionItem),
    );
    expect(motionItems.length, 4);
    for (final item in motionItems) {
      expect(item.animate, false);
    }
    final pendingSurface = find.byKey(AppSlidableTaskRow.surfaceKey).first;
    // Plain list: no card fill/decoration around a bucket, and a lone row has
    // no separator.
    expect(tester.widget(pendingSurface), isA<Column>());
    expect(find.byType(DecoratedSliver), findsNothing);
    expect(_hairlineIn(pendingSurface), findsNothing);
    expect(
      tester.getSize(find.byKey(AppSlidableTaskRow.surfaceKey).first).height,
      // The lone row of a bucket has no separator slot.
      closeTo(InboxTaskRowTokens.defaultSurfaceHeight - 1, 0.1),
    );
  });

  testWidgets('pending groups stack only tasks after the first three',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      4,
      (index) => Task(
        id: 'stack-pending-$index',
        userId: 'user-1',
        title: '堆叠任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('堆叠任务0'), findsOneWidget);
    expect(find.text('堆叠任务1'), findsOneWidget);
    expect(find.text('堆叠任务2'), findsOneWidget);
    expect(find.byType(AppStackedTaskSliver<Task>), findsOneWidget);
    expect(find.text('堆叠任务3'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('堆叠任务0')).dy,
      lessThan(tester.getTopLeft(find.text('堆叠任务2')).dy),
    );
  });

  testWidgets('pending stack exposed card gap matches regular task gap',
      (tester) async {
    expect(AppTaskStackTokens.backCardOffset, AppSpacing.sm);
  });

  testWidgets('stacked task card keeps the regular task card height',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      4,
      (index) => Task(
        id: 'height-stack-pending-$index',
        userId: 'user-1',
        title: '高度任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final regularSurface = find.ancestor(
      of: find.text('高度任务0'),
      matching: find.byKey(AppSlidableTaskRow.surfaceKey),
    );
    final stackedSurface = find.ancestor(
      of: find.text('高度任务2'),
      matching: find.byKey(AppSlidableTaskRow.surfaceKey),
    );

    expect(
      find.ancestor(
        of: find.text('高度任务2'),
        matching: find.byType(AppStackedTaskSliver<Task>),
      ),
      findsOneWidget,
    );
    expect(
      tester.getSize(stackedSurface).height,
      tester.getSize(regularSurface).height,
    );
  });

  testWidgets('expanded stack rests on real list pitch matching regular gap',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    // 带逾期 badge 的卡（meta 行更高），确保 stride 与真实 intrinsic 高度对齐。
    final pendingTasks = List.generate(
      5,
      (index) => Task(
        id: 'pitch-stack-pending-$index',
        userId: 'user-1',
        title: '间距任务$index',
        dueAt: now.subtract(Duration(minutes: index + 1)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('展开逾期剩余任务'));
    await tester.pumpAndSettle();

    // 展开落定后，按视觉位置（surface top）排序，相邻卡间距应处处相等
    // 且等于固定 stride —— 不依赖标签顺序，直接反映肉眼看到的间距。
    final surfaces = find.byKey(AppSlidableTaskRow.surfaceKey);
    final tops = [
      for (final element in surfaces.evaluate())
        (element.renderObject! as RenderBox).localToGlobal(Offset.zero).dy,
    ]..sort();
    final pitches = [
      for (var i = 1; i < tops.length; i += 1) tops[i] - tops[i - 1],
    ];

    expect(tops.length, 5);
    for (final pitch in pitches) {
      expect(pitch, closeTo(AppTaskStackTokens.expandedItemStride, 0.5));
    }
  });

  testWidgets('tapping pending stack expands all tasks', (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      4,
      (index) => Task(
        id: 'expand-stack-pending-$index',
        userId: 'user-1',
        title: '展开任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('展开今天剩余任务'));
    await tester.pumpAndSettle();

    expect(find.text('展开任务0'), findsOneWidget);
    expect(find.text('展开任务1'), findsOneWidget);
    expect(find.text('展开任务2'), findsOneWidget);
    expect(find.text('展开任务3'), findsOneWidget);
  });

  testWidgets('tapping stacked card surface expands the group', (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      4,
      (index) => Task(
        id: 'surface-expand-stack-$index',
        userId: 'user-1',
        title: '堆叠点击任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(pending: pendingTasks, now: now),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final stackedSurface = find.ancestor(
      of: find.text('堆叠点击任务2'),
      matching: find.byKey(AppSlidableTaskRow.surfaceKey),
    );
    await tester.tapAt(tester.getCenter(stackedSurface));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('收起今天剩余任务'), findsOneWidget);
  });

  testWidgets('expanded pending stack can collapse back to three cards',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      4,
      (index) => Task(
        id: 'collapse-stack-pending-$index',
        userId: 'user-1',
        title: '收起任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('展开今天剩余任务'));
    await tester.pumpAndSettle();
    expect(find.text('收起任务3'), findsOneWidget);

    final headingTop = tester.getTopLeft(find.text('今天 4')).dy;
    final toggleTop = tester.getTopLeft(find.bySemanticsLabel('收起今天剩余任务')).dy;
    expect((toggleTop - headingTop).abs(), lessThanOrEqualTo(AppSpacing.sm));

    await tester.tap(find.bySemanticsLabel('收起今天剩余任务'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final reveal = tester.renderObject<RenderSliver>(
      find.byKey(AppStackedTaskSliver.expandedRevealKey),
    );
    final stackedCount =
        pendingTasks.length - AppTaskStackTokens.pinnedVisibleCount;
    expect(
      reveal.geometry!.scrollExtent,
      greaterThan(collapsedHeight(stackedCount)),
    );
    expect(
      reveal.geometry!.scrollExtent,
      lessThan(expandedHeight(stackedCount)),
    );
    await tester.pumpAndSettle();

    expect(find.text('收起任务0'), findsOneWidget);
    expect(find.text('收起任务1'), findsOneWidget);
    expect(find.text('收起任务2'), findsOneWidget);
    expect(find.text('收起任务3'), findsOneWidget);
  });

  testWidgets('pending stack collapse settles without overshoot',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      5,
      (index) => Task(
        id: 'collapse-smooth-stack-$index',
        userId: 'user-1',
        title: '收起平滑任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(pending: pendingTasks, now: now),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('展开今天剩余任务'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('收起今天剩余任务'));
    await tester.pump();

    final sampledTops = <double>[];
    for (var frame = 0; frame < 40; frame += 1) {
      await tester.pump(const Duration(milliseconds: 16));
      sampledTops.add(tester.getTopLeft(find.text('收起平滑任务4')).dy);
    }
    await tester.pumpAndSettle();
    final settledTop = tester.getTopLeft(find.text('收起平滑任务4')).dy;

    expect(sampledTops, isNotEmpty);
    expect(
      sampledTops.every((top) => top >= settledTop - 0.5),
      isTrue,
    );
  });

  testWidgets('pending stack expand drives an intermediate height reveal',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      4,
      (index) => Task(
        id: 'animated-stack-pending-$index',
        userId: 'user-1',
        title: '动画任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final revealFinder = find.byKey(AppStackedTaskSliver.expandedRevealKey);
    final collapsedExtent =
        tester.renderObject<RenderSliver>(revealFinder).geometry!.scrollExtent;

    await tester.tap(find.bySemanticsLabel('展开今天剩余任务'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    final reveal = tester.renderObject<RenderSliver>(revealFinder);
    final stackedCount =
        pendingTasks.length - AppTaskStackTokens.pinnedVisibleCount;
    expect(reveal.geometry!.scrollExtent, greaterThan(collapsedExtent));
    expect(
      reveal.geometry!.scrollExtent,
      lessThan(expandedHeight(stackedCount)),
    );
  });

  testWidgets('pending stack smoothly moves lower cards into list position',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      4,
      (index) => Task(
        id: 'move-stack-pending-$index',
        userId: 'user-1',
        title: '位移动画任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final collapsedTop = tester.getTopLeft(find.text('位移动画任务3')).dy;
    await tester.tap(find.bySemanticsLabel('展开今天剩余任务'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final movingTop = tester.getTopLeft(find.text('位移动画任务3')).dy;
    await tester.pumpAndSettle();
    final expandedTop = tester.getTopLeft(find.text('位移动画任务3')).dy;

    expect(movingTop, greaterThan(collapsedTop));
    expect(movingTop, lessThan(expandedTop));
  });

  testWidgets('lazy tail card reveals without opacity layers', (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      8,
      (index) => Task(
        id: 'tail-fade-stack-$index',
        userId: 'user-1',
        title: '尾部过渡任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(pending: pendingTasks, now: now),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tailText = find.text('尾部过渡任务5');
    final tailScale = find.ancestor(
      of: tailText,
      matching: find.byType(ScaleTransition),
    );
    expect(tailScale, findsOneWidget);
    // The scaled content is the task card plus its back sheet, which fades via
    // colour alpha rather than an Opacity layer.
    final tailPose = tester.widget<ScaleTransition>(tailScale.first).child;
    expect(tailPose, isA<Stack>());
    expect((tailPose as Stack).children.first, isA<RepaintBoundary>());
    expect(
      find.descendant(
        of: find.byWidget((tailPose as Stack).children.last),
        matching: find.byType(Opacity),
      ),
      findsNothing,
    );

    await tester.tap(find.bySemanticsLabel('展开今天剩余任务'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    final movingScale =
        tester.widget<ScaleTransition>(tailScale.first).scale.value;
    expect(movingScale, greaterThan(AppTaskStackTokens.thirdCardScale));
    expect(movingScale, lessThan(AppMotion.restScale));

    await tester.pumpAndSettle();
    expect(
      tester.widget<ScaleTransition>(tailScale.first).scale.value,
      closeTo(
        AppMotion.restScale,
        AppTaskStackTokens.motionEndpointTolerance,
      ),
    );
  });

  testWidgets('pending stack reveal fully contains the last expanded card',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      5,
      (index) => Task(
        id: 'clip-stack-pending-$index',
        userId: 'user-1',
        title: '裁切任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('展开今天剩余任务'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 360));

    final reveal = tester.renderObject<RenderSliver>(
      find.byKey(AppStackedTaskSliver.expandedRevealKey),
    );
    final revealOrigin = MatrixUtils.transformPoint(
      reveal.getTransformTo(null),
      Offset.zero,
    ).dy;
    final revealBottom = revealOrigin + reveal.geometry!.paintExtent;
    final lastSurfaceBottom = tester
        .getBottomLeft(
          find.ancestor(
            of: find.text('裁切任务4'),
            matching: find.byKey(AppSlidableTaskRow.surfaceKey),
          ),
        )
        .dy;

    expect(lastSurfaceBottom, lessThanOrEqualTo(revealBottom));
  });

  testWidgets('pending stack uses lazy sliver-driven physical card pose',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      4,
      (index) => Task(
        id: 'physical-stack-pending-$index',
        userId: 'user-1',
        title: '物理堆叠任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final stack = find.byType(AppStackedTaskSliver<Task>);
    expect(
        find.descendant(of: stack, matching: find.byType(Flow)), findsNothing);
    expect(
      find.byKey(AppStackedTaskSliver.expandedRevealKey),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: stack,
        matching: find.byWidgetPredicate(
          (widget) => widget is MotionBuilder && widget is! SingleMotionBuilder,
        ),
      ),
      findsNothing,
    );
  });

  testWidgets('large pending stack settles into lazy sliver rows',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final taskCount = InboxPageTokens.completedPageSize *
        InboxPageTokens.completedLoadMoreStep *
        AppTaskStackTokens.maxCollapsedItems;
    final lastTaskIndex = taskCount - 1;
    final pendingTasks = List.generate(
      taskCount,
      (index) => Task(
        id: 'lazy-stack-pending-$index',
        userId: 'user-1',
        title: '懒构建任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('懒构建任务$lastTaskIndex'), findsNothing);
    expect(find.byType(Slidable).evaluate().length, lessThan(taskCount));

    await tester.tap(find.bySemanticsLabel('展开今天剩余任务'));
    await tester.pump();

    expect(find.text('懒构建任务$lastTaskIndex'), findsNothing);
    expect(find.byType(Slidable).evaluate().length, lessThan(taskCount));

    await tester.pumpAndSettle();

    expect(find.text('懒构建任务$lastTaskIndex'), findsNothing);
    expect(find.byType(AppStackedTaskSliver<Task>), findsOneWidget);
    expect(find.byType(Slidable).evaluate().length, lessThan(taskCount));
  });

  testWidgets('three-item pending groups stay as a regular list',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      3,
      (index) => Task(
        id: 'short-pending-$index',
        userId: 'user-1',
        title: '普通任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppStackedTaskSliver<Task>), findsNothing);
    expect(find.text('普通任务0'), findsOneWidget);
    expect(find.text('普通任务1'), findsOneWidget);
    expect(find.text('普通任务2'), findsOneWidget);
    expect(find.bySemanticsLabel('展开今天剩余任务'), findsNothing);
  });

  testWidgets(
      'collapsed pending stack keeps visible slidable rows and checkbox',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      4,
      (index) => Task(
        id: 'interactive-stack-pending-$index',
        userId: 'user-1',
        title: '交互任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: pendingTasks,
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Slidable), findsNWidgets(4));
    expect(find.bySemanticsLabel('标记为已完成'), findsNWidgets(4));
  });

  testWidgets('reduced motion stack does not create motion builders',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      4,
      (index) => Task(
        id: 'reduced-stack-pending-$index',
        userId: 'user-1',
        title: '无动效堆叠任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: CustomScrollView(
              slivers: [
                _buildInboxTasksSection(
                  pending: pendingTasks,
                  now: now,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppStackedTaskSliver<Task>),
        matching: find.byType(SingleMotionBuilder),
      ),
      findsNothing,
    );
  });

  testWidgets('expanded pending stack keeps moved-task diff motion',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = List.generate(
      4,
      (index) => Task(
        id: 'stack-transition-$index',
        userId: 'user-1',
        title: '动效任务$index',
        dueAt: now.add(Duration(minutes: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: _InboxTasksSectionToggleHarness(
            initialPending: pendingTasks,
            initialCompleted: const [],
            now: now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('展开今天剩余任务'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('标记为已完成').first);
    await tester.pump();

    expect(
      find.byKey(const ValueKey('diff-stack-transition-0')),
      findsOneWidget,
    );
    final existingMotion = tester.widget<AppTaskListMotionItem>(
      find.byKey(const ValueKey('diff-stack-transition-1')),
    );
    expect(existingMotion.animate, false);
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
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData.dark(),
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildInboxTasksSection(
                pending: [pending],
                completed: [completed],
                now: now,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();

    final pendingTitle = tester.widget<Text>(find.text('交作业'));
    final completedTitle = tester.widget<Text>(find.text('进行讲座'));
    final completedCount = tester.widget<Text>(find.text('1'));

    expect(pendingTitle.style?.color, AppColors.darkTextPrimary);
    expect(completedTitle.style?.color, AppColors.darkTextSecondary);
    expect(completedCount.style?.color, AppColors.darkTextTertiary);
  });

  testWidgets('inbox task row keeps checkbox motion and InkWell ripples',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: InboxTaskRow(
              title: '外层不缩放',
              timeLabel: '今天',
              onTap: () {},
              onCheckboxTap: (_) {},
              checkbox: const InboxTaskCheckbox(checked: false),
            ),
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(InboxTaskCheckbox),
        matching: find.byType(SingleMotionBuilder),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: find.byType(InboxTaskRow), matching: find.byType(InkWell)),
      findsNWidgets(2),
    );
  });

  testWidgets('checkbox checkmark animates through motor progress',
      (tester) async {
    var checked = false;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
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

  testWidgets('completing the first task of a stacked group removes it',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final tasks = [
      for (var i = 0; i < 4; i++)
        Task(
          id: 'overdue-$i',
          userId: 'user-1',
          title: '逾期任务$i',
          dueAt: now.subtract(Duration(days: 10 - i)),
        ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: _InboxTasksSectionToggleHarness(
            initialPending: tasks,
            initialCompleted: const [],
            now: now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('逾期任务0'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('标记为已完成').first);
    await tester.pumpAndSettle();

    expect(find.text('逾期任务0'), findsNothing);
  });

  testWidgets('quick undo while the completed row is leaving restores it',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final tasks = [
      for (var i = 0; i < 4; i++)
        Task(
          id: 'undo-$i',
          userId: 'user-1',
          title: '撤销任务$i',
          dueAt: now.subtract(Duration(days: 10 - i)),
        ),
    ];
    final harnessKey = GlobalKey<_InboxTasksSectionToggleHarnessState>();

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: _InboxTasksSectionToggleHarness(
            key: harnessKey,
            initialPending: tasks,
            initialCompleted: const [],
            now: now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('标记为已完成').first);
    await tester.pump(const Duration(milliseconds: 150));
    // Undo from the toast: the task comes back as pending mid-animation.
    harnessKey.currentState!._toggleComplete(
      tasks.first.copyWith(isCompleted: true, status: TaskStatus.completed),
    );
    await tester.pumpAndSettle();

    final header = tester
        .widgetList<RichText>(find.byType(RichText))
        .map((text) => text.text.toPlainText())
        .firstWhere((text) => text.startsWith('逾期'));
    expect(header, '逾期 4');
    expect(find.text('撤销任务0'), findsOneWidget);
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
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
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

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('标记为已完成'));
    await tester.pump();

    final items = tester.widgetList<AppTaskListMotionItem>(
      find.byType(AppTaskListMotionItem),
    );
    expect(items.any((item) => !item.visible && !item.fade), true);
    expect(
        find.byKey(const ValueKey('diff-pending-transition')), findsOneWidget);
    final existingCompletedMotion = tester.widget<AppTaskListMotionItem>(
      find.byKey(const ValueKey('diff-existing-completed')),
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
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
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

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('标记为未完成'));
    await tester.pump();

    final items = tester.widgetList<AppTaskListMotionItem>(
      find.byType(AppTaskListMotionItem),
    );
    expect(items.any((item) => !item.visible && !item.fade), true);
    expect(find.byKey(const ValueKey('diff-completed-transition')),
        findsOneWidget);
    final existingPendingMotion = tester.widget<AppTaskListMotionItem>(
      find.byKey(const ValueKey('diff-existing-pending')),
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
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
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
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(accessibleNavigation: true),
          child: Scaffold(
            body: CustomScrollView(
              slivers: [
                _buildInboxTasksSection(
                  pending: [task],
                  now: now,
                  onTaskComplete: (_, __) => completeTapCount += 1,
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

InboxTasksSection _buildInboxTasksSection({
  required DateTime now,
  List<Task> pending = const [],
  List<Task> completed = const [],
  double horizontalInset = AppSpacing.none,
  String emptyMessage = '暂无待办',
  void Function(Task task)? onTaskOpen,
  void Function(Task task, Offset checkboxCenter)? onTaskComplete,
  void Function(Task task)? onTaskDelete,
}) {
  final buckets = partitionInboxTasks(pending, now);
  return InboxTasksSection(
    pendingGroups: buckets.pendingGroups,
    pendingCount: buckets.pendingCount,
    todayPendingCount: buckets.todayPendingCount,
    overduePendingCount: buckets.overduePendingCount,
    completed: completed,
    now: now,
    emptyMessage: emptyMessage,
    onTaskOpen: onTaskOpen ?? (_) {},
    onTaskComplete: onTaskComplete ?? (_, __) {},
    onTaskDelete: onTaskDelete ?? (_) {},
    horizontalInset: horizontalInset,
  );
}

class _InboxTasksSectionToggleHarness extends StatefulWidget {
  const _InboxTasksSectionToggleHarness({
    super.key,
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
        _buildInboxTasksSection(
          pending: _pending,
          completed: _completed,
          now: widget.now,
          onTaskComplete: (task, _) => _toggleComplete(task),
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
