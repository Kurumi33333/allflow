import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/active_now_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:allflow/features/calendar/presentation/providers/calendar_tasks_provider.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_day_agenda_sheet.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_day_timeline.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_grid.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_plan_day_sheet.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_card.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_large_title_sliver_header.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:motor/motor.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTodayTasksNotifier extends TodayTasksNotifier {
  _FakeTodayTasksNotifier(this._initialTasks);

  final List<Task> _initialTasks;

  @override
  Future<List<Task>> build() async => _initialTasks;
}

class _FakeSharedTasksNotifier extends SharedTasksNotifier {
  _FakeSharedTasksNotifier(this._initialTasks);

  final List<SharedTask> _initialTasks;

  @override
  Future<List<SharedTask>> build() async => _initialTasks;
}

late SharedPreferences _prefs;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  testWidgets('calendar empty state keeps agenda action without empty timeline',
      (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        CalendarPage(onCreateTaskAt: (_) {}),
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier([])),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await _scrollUntilVisible(tester, find.text('当天没有任务'));

    expect(find.text('当天没有任务'), findsOneWidget);

    final badge = tester.widget<AppIconBadge>(find.byType(AppIconBadge));
    expect(badge.backgroundColor, AppColors.surfaceMuted);
    expect(badge.iconColor, AppColors.textTertiary);
    expect(find.byKey(AppEmptyState.quietShellKey), findsOneWidget);
    expect(find.byKey(AppEmptyState.standardShellKey), findsNothing);
    expect(find.byType(CalendarDayTimeline), findsOneWidget);
    expect(find.byKey(CalendarDayTimeline.timelineKey), findsNothing);
    expect(find.text('查看日程'), findsOneWidget);
  });

  testWidgets('agenda hour and current-time labels stay on one line', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 12, 14);
    await tester.pumpWidget(
      _buildTestApp(
        CalendarDayAgendaSheet(
          date: DateTime(2026, 10, 12),
          now: now,
          tasks: const [],
          canCreateTask: true,
        ),
      ),
    );
    await tester.pump();

    final hourRow = find.byKey(CalendarDayAgendaSheet.hourKey(14));
    final hourLabel = find.descendant(
      of: hourRow,
      matching: find.text('14:00'),
    );
    final nowLabel = find.descendant(
      of: hourRow,
      matching: find.text('现在'),
    );

    expect(tester.getSize(hourLabel).height, lessThan(AppSpacing.lg));
    expect(tester.getSize(nowLabel).height, lessThan(AppSpacing.lg));
  });

  testWidgets('calendar accepts repeated focus date requests', (tester) async {
    final overrides = [
      todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier([])),
    ];
    await tester.pumpWidget(
      _buildTestApp(
        CalendarPage(
          focusDate: DateTime(2026, 10, 12),
          focusDateRequest: 1,
        ),
        overrides: overrides,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final grid = tester.widget<CalendarMonthGrid>(
      find.byType(CalendarMonthGrid),
    );
    expect(grid.selectedDate, DateTime(2026, 10, 12));
    expect(grid.isExpanded, isFalse);

    await tester.pumpWidget(
      _buildTestApp(
        CalendarPage(
          focusDate: DateTime(2026, 11, 2),
          focusDateRequest: 2,
        ),
        overrides: overrides,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final updatedGrid = tester.widget<CalendarMonthGrid>(
      find.byType(CalendarMonthGrid),
    );
    expect(updatedGrid.visibleMonth, DateTime(2026, 11));
    expect(updatedGrid.selectedDate, DateTime(2026, 11, 2));
    expect(updatedGrid.isExpanded, isFalse);
  });

  testWidgets('selecting a day opens its workspace and creates on that date', (
    tester,
  ) async {
    DateTime? createdAt;
    final today = DateTime.now();
    final tappedDate = DateTime(today.year, today.month, today.day + 1);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildTestApp(
        CalendarPage(
          onCreateTaskAt: (date) => createdAt = date,
        ),
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier([])),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await _expandCalendar(tester);

    expect(
      tester
          .widget<CalendarMonthGrid>(find.byType(CalendarMonthGrid))
          .isExpanded,
      isTrue,
    );
    await tester.tap(find.byKey(ValueKey(tappedDate.toIso8601String())));
    await tester.pumpAndSettle();

    final grid = tester.widget<CalendarMonthGrid>(
      find.byType(CalendarMonthGrid),
    );
    expect(grid.selectedDate, tappedDate);
    expect(grid.isExpanded, isFalse);
    expect(find.text('新建任务'), findsOneWidget);

    await tester.tap(find.text('新建任务'));
    await tester.pumpAndSettle();

    expect(createdAt,
        DateTime(tappedDate.year, tappedDate.month, tappedDate.day, 23, 59));
  });

  testWidgets('day action creates a task on the populated selected date', (
    tester,
  ) async {
    DateTime? createdAt;
    final selectedDate = DateTime(2026, 10, 11);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildTestApp(
        CalendarPage(
          focusDate: selectedDate,
          focusDateRequest: 1,
          onCreateTaskAt: (date) => createdAt = date,
        ),
        overrides: [
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier([
              Task(
                id: 'selected-date-task',
                userId: 'user-1',
                title: '当天任务',
                dueAt: DateTime(2026, 10, 11, 14),
              ),
            ]),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final createAction = find.byKey(
      const ValueKey('calendar-create-task-button'),
    );
    await tester.tap(createAction);
    await tester.pumpAndSettle();

    expect(createdAt, DateTime(2026, 10, 11, 23, 59));
  });

  testWidgets('calendar planner can create a task for the selected date',
      (tester) async {
    DateTime? scheduledDate;
    final today = DateTime.now();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildTestApp(
        CalendarPage(onCreateTaskAt: (date) => scheduledDate = date),
        overrides: [
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier([
              Task(
                id: 'task-tomorrow',
                userId: 'user-1',
                title: '明天任务',
                dueAt: DateTime(today.year, today.month, today.day + 1, 9),
              ),
            ]),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final plannerQuickAction = find.byKey(
      const ValueKey('calendar-plan-day-button'),
    );
    expect(plannerQuickAction, findsOneWidget);
    final emptyStatePlanAction = find.text('安排待办到这一天');
    await _scrollUntilVisible(tester, emptyStatePlanAction);
    await tester.ensureVisible(emptyStatePlanAction);
    await tester.pumpAndSettle();
    expect(emptyStatePlanAction, findsOneWidget);
    await tester.tap(emptyStatePlanAction);
    await tester.pumpAndSettle();

    expect(find.byType(CalendarPlanDaySheet), findsOneWidget);
    await tester.tap(find.text('新建任务'));
    await tester.pumpAndSettle();

    expect(
      scheduledDate,
      DateTime(today.year, today.month, today.day, 23, 59),
    );
  });

  testWidgets('calendar agenda creates a task at the selected hour',
      (tester) async {
    DateTime? createdAt;
    final today = DateTime.now();
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildTestApp(
        CalendarPage(onCreateTaskAt: (date) => createdAt = date),
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier([])),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await _scrollUntilVisible(tester, find.text('查看日程'));
    await tester.tap(find.text('查看日程'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarDayAgendaSheet), findsOneWidget);

    final agendaViewport = tester.getRect(
      find.descendant(
        of: find.byType(CalendarDayAgendaSheet),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    final currentHourRow = tester.getRect(
      find.byKey(CalendarDayAgendaSheet.hourKey(today.hour)),
    );
    expect(agendaViewport.overlaps(currentHourRow), isTrue);

    final addAtCurrentHour = find.byKey(
      CalendarDayAgendaSheet.addTaskKey(today.hour),
    );
    await tester.ensureVisible(addAtCurrentHour);
    await tester.tap(addAtCurrentHour);
    await tester.pumpAndSettle();

    expect(
      createdAt,
      DateTime(today.year, today.month, today.day, today.hour),
    );
  });

  testWidgets('calendar agenda opens a selected task in the editor',
      (tester) async {
    final today = DateTime.now();
    final task = Task(
      id: 'agenda-edit-task',
      userId: 'user-1',
      title: '准备答辩',
      dueAt: DateTime(today.year, today.month, today.day, today.hour),
    );
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildTestApp(
        const CalendarPage(),
        overrides: [
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier([task]),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await _scrollUntilVisible(tester, find.text('查看日程'));
    await tester.tap(find.text('查看日程'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(CalendarDayAgendaSheet.taskKey(task.id)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(EditTaskPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calendar planner schedules selected existing tasks',
      (tester) async {
    final selectedDate = DateTime(2026, 10, 11);
    final tasks = [
      Task(
        id: 'task-overdue',
        userId: 'user-1',
        title: '补交作业',
        dueAt: DateTime(2026, 10, 9, 14, 30),
      ),
      Task(
        id: 'task-future',
        userId: 'user-1',
        title: '准备汇报',
        dueAt: DateTime(2026, 10, 13, 9),
      ),
    ];
    final scheduledIds = <String>[];
    CalendarPlanDayResult? result;

    await tester.pumpWidget(
      _buildTestApp(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                showAppBottomSheet<CalendarPlanDayResult>(
                  context: context,
                  builder: (_) => CalendarPlanDaySheet(
                    date: selectedDate,
                    now: DateTime(2026, 10, 11, 12),
                    tasks: tasks,
                    canCreateTask: true,
                    onScheduleTask: (task) async {
                      scheduledIds.add(task.id);
                      return true;
                    },
                  ),
                ).then((value) => result = value);
              },
              child: const Text('open planner'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open planner'));
    await tester.pumpAndSettle();

    expect(find.text('补交作业'), findsOneWidget);
    expect(find.text('准备汇报'), findsOneWidget);
    await tester.tap(find.text('补交作业'));
    await tester.pump();
    await tester.tap(find.text('安排1项'));
    await tester.pumpAndSettle();

    expect(scheduledIds, ['task-overdue']);
    expect(result?.scheduledCount, 1);
  });

  testWidgets('calendar task list removes raised card background',
      (tester) async {
    final now = DateTime.now();
    final tasks = [
      Task(
        id: 'task-1',
        userId: 'user-1',
        title: '今天的任务',
        dueAt: DateTime(now.year, now.month, now.day, 9),
      ),
    ];

    await tester.pumpWidget(
      _buildTestApp(
        const CalendarPage(),
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier(tasks)),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await _scrollUntilVisible(tester, find.text('今天的任务'));
    expect(find.text('今天的任务'), findsOneWidget);
    expect(find.byType(InboxCard), findsNothing);
  });

  testWidgets('calendar timeline groups colliding tasks and preserves totals',
      (tester) async {
    final selectedDate = DateTime(2026, 10, 11);
    final tasks = [
      Task(
        id: 'task-one',
        userId: 'user-1',
        title: '任务一',
        dueAt: DateTime(2026, 10, 11, 9),
      ),
      Task(
        id: 'task-two',
        userId: 'user-1',
        title: '任务二',
        dueAt: DateTime(2026, 10, 11, 9, 15),
      ),
      Task(
        id: 'task-three',
        userId: 'user-1',
        title: '任务三',
        dueAt: DateTime(2026, 10, 11, 15),
      ),
    ];

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        _buildTestApp(
          Scaffold(
            body: Center(
              child: SizedBox(
                width: 360,
                child: CalendarDayTimeline(
                  tasks: tasks,
                  now: DateTime(2026, 10, 12),
                  selectedDate: selectedDate,
                ),
              ),
            ),
          ),
          theme: theme,
        ),
      );
      await tester.pump();

      final clusteredMarker =
          find.byKey(const ValueKey('calendar-day-timeline-marker-0'));
      final separateMarker =
          find.byKey(const ValueKey('calendar-day-timeline-marker-1'));
      expect(find.text('2'), findsOneWidget);
      expect(
        tester
            .getRect(clusteredMarker)
            .overlaps(tester.getRect(separateMarker)),
        isFalse,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == '所选日期的任务时间轴，共 3 项',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('calendar month switch buttons sit after the month title',
      (tester) async {
    final now = DateTime.now();

    await tester.pumpWidget(
      _buildTestApp(
        const CalendarPage(),
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier([])),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await _expandCalendar(tester);

    await _scrollUntilVisible(tester, find.byType(CalendarMonthGrid));
    final grid = find.byType(CalendarMonthGrid);
    final monthTitle = find.descendant(
      of: grid,
      matching: find.text(DateFormat.yMMMM('zh_CN').format(now)),
    );
    final previousButton = find.descendant(
      of: grid,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is AppIconButton &&
            widget.icon == AppIcons.chevron_left_rounded,
      ),
    );
    final nextButton = find.descendant(
      of: grid,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is AppIconButton &&
            widget.icon == AppIcons.chevron_right_rounded,
      ),
    );
    final toggleButton = find.descendant(
      of: grid,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is AppIconButton &&
            widget.icon == AppIcons.keyboard_arrow_up,
      ),
    );
    final todayButton = find.descendant(
      of: grid,
      matching: find.byWidgetPredicate(
        (widget) => widget is AppPressableSurface && widget.tooltip == '回到今日',
      ),
    );

    expect(previousButton, findsOneWidget);
    expect(monthTitle, findsOneWidget);
    expect(nextButton, findsOneWidget);
    expect(todayButton, findsOneWidget);
    expect(find.text('今'), findsOneWidget);
    expect(toggleButton, findsOneWidget);
    for (final button in [previousButton, nextButton, toggleButton]) {
      final iconButton = tester.widget<AppIconButton>(button);
      expect(iconButton.variant, AppActionVariant.tertiary);
      expect(iconButton.shadowEnabled, isFalse);
      expect(iconButton.shadow, isNull);
    }
    expect(
      tester.getRect(monthTitle).right,
      lessThan(tester.getRect(previousButton).left),
    );
    expect(
      tester.getRect(previousButton).right,
      lessThanOrEqualTo(tester.getRect(nextButton).left),
    );
    expect(
      tester.getRect(nextButton).right,
      lessThan(tester.getRect(todayButton).left),
    );
    expect(
      tester.getRect(todayButton).right,
      lessThan(tester.getRect(toggleButton).left),
    );

    final disabledTodayButton = tester.widget<AppPressableSurface>(todayButton);
    expect(disabledTodayButton.onPressed, isNull);
    final disabledTodayText = tester.widget<Text>(find.text('今'));
    expect(disabledTodayText.style?.color, AppColors.disabledText);
  });

  testWidgets('calendar today shortcut jumps back to selected today',
      (tester) async {
    final now = DateTime.now();

    await tester.pumpWidget(
      _buildTestApp(
        const CalendarPage(),
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier([])),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final grid = find.byType(CalendarMonthGrid);
    final todayButton = find.descendant(
      of: grid,
      matching: find.byWidgetPredicate(
        (widget) => widget is AppPressableSurface && widget.tooltip == '回到今日',
      ),
    );

    await tester.tap(
      find.descendant(
        of: grid,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is AppIconButton &&
              widget.icon == AppIcons.chevron_left_rounded,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final enabledTodayButton = tester.widget<AppPressableSurface>(todayButton);
    expect(enabledTodayButton.onPressed, isNotNull);
    expect(
      tester.widget<Text>(find.text('今')).style?.color,
      AppColors.primary,
    );
    expect(
      find.descendant(
        of: grid,
        matching: find.text(DateFormat.yMMMM('zh_CN').format(now)),
      ),
      findsNothing,
    );

    await tester.tap(todayButton);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: grid,
        matching: find.text(DateFormat.yMMMM('zh_CN').format(now)),
      ),
      findsOneWidget,
    );
    expect(tester.widget<AppPressableSurface>(todayButton).onPressed, isNull);
  });

  testWidgets('calendar month navigation preserves day and clamps short months',
      (tester) async {
    final now = DateTime.now();
    final januaryYear = now.month == DateTime.january ? now.year : now.year + 1;
    final monthsUntilJanuary =
        (januaryYear - now.year) * 12 + DateTime.january - now.month;

    await tester.pumpWidget(
      _buildTestApp(
        const CalendarPage(),
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier([])),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await _expandCalendar(tester);

    final grid = find.byType(CalendarMonthGrid);
    final nextMonthButton = find.descendant(
      of: grid,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is AppIconButton &&
            widget.icon == AppIcons.chevron_right_rounded,
      ),
    );
    for (var month = 0; month < monthsUntilJanuary; month++) {
      await tester.ensureVisible(nextMonthButton);
      await tester.tap(nextMonthButton);
      await tester.pumpAndSettle();
    }

    final january31 =
        find.byKey(ValueKey(DateTime(januaryYear, 1, 31).toIso8601String()));
    await tester.ensureVisible(january31);
    await tester.tap(january31);
    await tester.pumpAndSettle();

    final pageScroll = find
        .descendant(
          of: find.byType(AppLargeTitlePageScaffold),
          matching: find.byType(CustomScrollView),
        )
        .first;
    await tester.drag(pageScroll, const Offset(0, 420));
    await tester.pumpAndSettle();

    final februaryLastDay = DateTime(januaryYear, 3, 0).day;
    await tester.ensureVisible(nextMonthButton);
    await tester.tap(nextMonthButton);
    await tester.pumpAndSettle();
    expect(
      tester.widget<CalendarMonthGrid>(grid).selectedDate,
      DateTime(januaryYear, 2, februaryLastDay),
    );

    await tester.ensureVisible(nextMonthButton);
    await tester.tap(nextMonthButton);
    await tester.pumpAndSettle();
    expect(
      tester.widget<CalendarMonthGrid>(grid).selectedDate,
      DateTime(januaryYear, 3, februaryLastDay),
    );

    final previousMonthButton = find.descendant(
      of: grid,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is AppIconButton &&
            widget.icon == AppIcons.chevron_left_rounded,
      ),
    );
    await tester.ensureVisible(previousMonthButton);
    await tester.tap(previousMonthButton);
    await tester.pumpAndSettle();
    expect(
      tester.widget<CalendarMonthGrid>(grid).selectedDate,
      DateTime(januaryYear, 2, februaryLastDay),
    );
  });

  testWidgets('calendar uses one page scroll with pinned large title',
      (tester) async {
    final now = DateTime.now();
    final tasks = List.generate(
      30,
      (index) => Task(
        id: 'task-$index',
        userId: 'user-1',
        title: '任务 $index',
        dueAt: DateTime(now.year, now.month, now.day, 9, index),
      ),
    );

    await tester.pumpWidget(
      _buildTestApp(
        const CalendarPage(),
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier(tasks)),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(AppLargeTitleSliverHeader), findsOneWidget);

    final calendarTopBefore =
        tester.getTopLeft(find.byType(CalendarMonthGrid)).dy;
    final pageScroll = find
        .descendant(
          of: find.byType(AppLargeTitlePageScaffold),
          matching: find.byType(CustomScrollView),
        )
        .first;
    final taskScrollable = find
        .descendant(
          of: pageScroll,
          matching: find.byType(Scrollable),
        )
        .first;
    final scrollPositionBefore =
        tester.state<ScrollableState>(taskScrollable).position.pixels;

    await tester.drag(pageScroll, const Offset(0, -320));
    await tester.pump();

    final calendarTopAfter =
        tester.getTopLeft(find.byType(CalendarMonthGrid)).dy;
    final scrollPositionAfter =
        tester.state<ScrollableState>(taskScrollable).position.pixels;

    expect(calendarTopAfter, lessThan(calendarTopBefore));
    expect(scrollPositionAfter, greaterThan(scrollPositionBefore));
  });

  testWidgets('calendar title surface keeps scrolling dates clear and tappable',
      (tester) async {
    final now = DateTime.now();
    final tasks = List.generate(
      30,
      (index) => Task(
        id: 'task-$index',
        userId: 'user-1',
        title: '任务 $index',
        dueAt: DateTime(now.year, now.month, now.day, 9, index),
      ),
    );

    await tester.pumpWidget(
      _buildTestApp(
        const CalendarPage(),
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier(tasks)),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await _expandCalendar(tester);

    final grid = find.byType(CalendarMonthGrid);
    final titleSurface =
        find.byKey(const Key('calendar-collapsed-header-scrim'));
    final safeTop = MediaQuery.paddingOf(tester.element(titleSurface)).top;
    expect(tester.getTopLeft(titleSurface).dy, 0);
    expect(
      tester.getRect(titleSurface).height,
      closeTo(safeTop + AppLargeTitleTokens.collapsedHeight, 1),
    );
    final pageScroll = find
        .descendant(
          of: find.byType(AppLargeTitlePageScaffold),
          matching: find.byType(CustomScrollView),
        )
        .first;

    await tester.drag(pageScroll, const Offset(0, -180));
    await tester.pumpAndSettle();

    final titleSurfaceRectAfter = tester.getRect(titleSurface);
    expect(
      titleSurfaceRectAfter.height,
      closeTo(safeTop + AppLargeTitleTokens.collapsedHeight, 1),
    );

    final nextDay = DateTime(now.year, now.month, now.day + 1);
    final nextDayCell = find.byKey(ValueKey(nextDay.toIso8601String()));
    expect(
      tester.getRect(nextDayCell).center.dy,
      greaterThan(titleSurfaceRectAfter.bottom),
    );
    await tester.tap(nextDayCell);
    await tester.pumpAndSettle();

    expect(
      tester.widget<CalendarMonthGrid>(grid).selectedDate,
      nextDay,
    );
  });

  testWidgets('calendar opens in month view and collapses with motor motion',
      (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        const CalendarPage(),
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier([])),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      tester
          .widget<CalendarMonthGrid>(find.byType(CalendarMonthGrid))
          .isExpanded,
      isFalse,
    );
    await _expandCalendar(tester);

    final motion = tester.widget<SingleMotionBuilder>(
      find.byKey(CalendarMonthGrid.dropdownMotionKey),
    );
    expect(
        tester
            .widget<CalendarMonthGrid>(find.byType(CalendarMonthGrid))
            .isExpanded,
        isTrue);
    expect(motion.motion, isA<CupertinoMotion>());
    expect(
      find.byKey(CalendarMonthGrid.repaintBoundaryKey),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(CalendarMonthGrid.viewportKey),
        matching: find.byType(OverflowBox),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('收起'));
    await tester.pump();

    expect(
      tester
          .widget<SingleMotionBuilder>(
            find.byKey(CalendarMonthGrid.dropdownMotionKey),
          )
          .value,
      0,
    );
  });

  testWidgets(
    'expanded October grid keeps holiday and workday labels inside phone cells',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _buildTestApp(
          Scaffold(
            body: Center(
              child: SizedBox(
                width: 360,
                child: SingleChildScrollView(
                  child: CalendarMonthGrid(
                    visibleMonth: DateTime(2026, 10),
                    selectedDate: DateTime(2026, 10, 11),
                    today: DateTime(2026, 10, 11),
                    localeTag: 'zh-CN',
                    taskCounts: const {},
                    dayMarkers: const {},
                    isExpanded: true,
                    onSelectDate: (_) {},
                    onMonthChanged: (_) {},
                    onSelectToday: () {},
                    onToggleExpanded: () {},
                  ),
                ),
              ),
            ),
          ),
          theme: AppTheme.light,
        ),
      );
      await tester.pumpAndSettle();

      for (var day = 1; day <= 7; day++) {
        final cell = find.byKey(
          ValueKey(DateTime(2026, 10, day).toIso8601String()),
        );
        final label = find.descendant(
          of: cell,
          matching: find.text(day == 1 ? '国庆' : '休'),
        );
        final cellRect = tester.getRect(cell);
        final dateRect = tester.getRect(
          find.descendant(of: cell, matching: find.text('$day')),
        );
        final labelRect = tester.getRect(label);

        expect(label, findsOneWidget);
        expect(labelRect.left, greaterThanOrEqualTo(cellRect.left));
        expect(labelRect.right, lessThanOrEqualTo(cellRect.right));
        expect(labelRect.top, greaterThan(dateRect.bottom));
      }

      final makeUpWorkday = find.descendant(
        of: find.byKey(
          ValueKey(DateTime(2026, 10, 10).toIso8601String()),
        ),
        matching: find.text('班'),
      );
      expect(makeUpWorkday, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('inline search shows cross-date task results without dialog', (
    tester,
  ) async {
    final now = DateTime.now();
    final tasks = [
      Task(
        id: 'task-today',
        userId: 'user-1',
        title: '今天复盘',
        dueAt: DateTime(now.year, now.month, now.day, 9),
      ),
      Task(
        id: 'task-tomorrow',
        userId: 'user-1',
        title: '英语答辩',
        dueAt: DateTime(now.year, now.month, now.day + 1, 14),
      ),
    ];

    await tester.pumpWidget(
      _buildTestApp(
        const CalendarPage(),
        overrides: [
          todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier(tasks)),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await _scrollUntilVisible(tester, find.text('今天复盘'));
    expect(find.text('今天复盘'), findsOneWidget);
    expect(find.text('英语答辩'), findsNothing);

    await tester.tap(find.byTooltip('搜索'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '英语');

    await tester.pump();
    expect(find.text('英语答辩'), findsNothing);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    await _scrollUntilVisible(tester, find.text('英语答辩'));
    expect(find.text('英语答辩'), findsOneWidget);
    expect(find.text('今天复盘'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    tester.widget<TextField>(find.byType(TextField)).focusNode?.unfocus();
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    await _scrollUntilVisible(tester, find.text('今天复盘'));
    expect(find.text('今天复盘'), findsOneWidget);
    expect(find.text('英语答辩'), findsNothing);
  });

  testWidgets(
    'calendar includes assigned space tasks once and excludes unassigned tasks',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final currentDate = DateTime.now();
      final now = DateTime(
        currentDate.year,
        currentDate.month,
        currentDate.day,
        19,
      );
      final selectedDate = DateTime(now.year, now.month, now.day);
      final userId = currentUserIdOrLocal();
      const pulledSharedTaskId = 'shared-already-in-personal-todo';
      final localTasks = [
        Task(
          id: 'personal-task',
          userId: userId,
          title: '个人待办',
          dueAt: DateTime(now.year, now.month, now.day, 9),
        ),
        Task(
          id: 'pulled-task-copy',
          userId: userId,
          title: '已加入个人待办',
          sharedTaskId: pulledSharedTaskId,
          dueAt: DateTime(now.year, now.month, now.day, 11),
        ),
      ];
      final sharedTasks = [
        SharedTask(
          id: 'shared-assigned',
          title: '准备空间汇报',
          spaceId: 'space-1',
          spaceName: '项目组',
          dueAt: DateTime(now.year, now.month, now.day, 14),
          createdBy: 'owner-id',
          assigneeId: userId,
        ),
        SharedTask(
          id: pulledSharedTaskId,
          title: '重复共享副本',
          spaceId: 'space-1',
          spaceName: '项目组',
          dueAt: DateTime(now.year, now.month, now.day, 11),
          createdBy: 'owner-id',
          assigneeId: userId,
        ),
        SharedTask(
          id: 'shared-completed',
          title: '已完成共享任务',
          spaceId: 'space-1',
          spaceName: '项目组',
          dueAt: DateTime(now.year, now.month, now.day, 16),
          createdBy: 'owner-id',
          assigneeId: userId,
          status: SharedTaskStatus.completed,
        ),
        SharedTask(
          id: 'shared-unclaimed',
          title: '待认领共享任务',
          spaceId: 'space-1',
          dueAt: DateTime(now.year, now.month, now.day, 17),
          createdBy: 'owner-id',
        ),
        SharedTask(
          id: 'shared-assigned-elsewhere',
          title: '其他成员的共享任务',
          spaceId: 'space-1',
          dueAt: DateTime(now.year, now.month, now.day, 18),
          createdBy: 'owner-id',
          assigneeId: 'another-user',
          status: SharedTaskStatus.inProgress,
        ),
      ];

      await tester.pumpWidget(
        _buildTestApp(
          CalendarPage(
            focusDate: selectedDate,
            focusDateRequest: 1,
          ),
          overrides: [
            activeNowProvider.overrideWith((ref) => Stream.value(now)),
            todayTasksProvider.overrideWith(
              () => _FakeTodayTasksNotifier(localTasks),
            ),
            sharedTasksProvider.overrideWith(
              () => _FakeSharedTasksNotifier(sharedTasks),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final grid = tester.widget<CalendarMonthGrid>(
        find.byType(CalendarMonthGrid),
      );
      expect(grid.taskCounts[selectedDate], 4);
      expect(grid.dayMarkers[selectedDate]?.overdueCount, 3);
      expect(grid.dayMarkers[selectedDate]?.completedCount, 1);

      final timeline = tester.widget<CalendarDayTimeline>(
        find.byType(CalendarDayTimeline),
      );
      expect(timeline.sharedTasks, hasLength(2));
      expect(find.text('4 项任务'), findsOneWidget);
      expect(find.text('已加入个人待办'), findsOneWidget);
      expect(find.text('重复共享副本'), findsNothing);
      expect(find.text('待认领共享任务'), findsNothing);
      expect(find.text('其他成员的共享任务'), findsNothing);

      await _scrollUntilVisible(tester, find.text('准备空间汇报'));
      expect(find.text('准备空间汇报'), findsOneWidget);
      await _scrollUntilVisible(tester, find.text('已完成共享任务'));
      expect(find.text('已完成共享任务'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Widget _buildTestApp(
  Widget home, {
  List<Override> overrides = const [],
  ThemeData? theme,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      sharedTasksProvider.overrideWith(
        () => _FakeSharedTasksNotifier(const <SharedTask>[]),
      ),
      // The calendar queries the DB for its window; serve the faked tasks.
      calendarTasksProvider.overrideWith(
        (ref) async* {
          yield ref.watch(todayTasksProvider).valueOrNull ?? const <Task>[];
        },
      ),
      ...overrides,
    ],
    child: MaterialApp(
      theme: theme,
      locale: const Locale('zh', 'CN'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
      builder: (context, child) {
        context.l10n;
        return child!;
      },
    ),
  );
}

Future<void> _expandCalendar(WidgetTester tester) async {
  await tester.tap(find.byTooltip('展开'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _scrollUntilVisible(WidgetTester tester, Finder target) async {
  final pageScroll = find
      .descendant(
        of: find.byType(AppLargeTitlePageScaffold),
        matching: find.byType(Scrollable),
      )
      .first;
  await tester.scrollUntilVisible(target, 120, scrollable: pageScroll);
}
