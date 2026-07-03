import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_grid.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_card.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_large_title_sliver_header.dart';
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

late SharedPreferences _prefs;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  testWidgets('calendar empty state uses quiet grey icon', (tester) async {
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

    expect(find.text('当天没有任务'), findsOneWidget);

    final badge = tester.widget<AppIconBadge>(find.byType(AppIconBadge));
    expect(badge.backgroundColor, AppColors.surfaceMuted);
    expect(badge.iconColor, AppColors.iconTertiary);
    expect(find.byKey(AppEmptyState.quietShellKey), findsOneWidget);
    expect(find.byKey(AppEmptyState.standardShellKey), findsNothing);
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

    expect(find.text('今天的任务'), findsOneWidget);
    expect(find.byType(InboxCard), findsNothing);
  });

  testWidgets('calendar month switch buttons flank the month title',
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
            widget.icon == AppIcons.keyboard_arrow_down,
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
      tester.getRect(previousButton).right,
      lessThan(tester.getRect(monthTitle).left),
    );
    expect(
      tester.getRect(monthTitle).right,
      lessThan(tester.getRect(nextButton).left),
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

  testWidgets('calendar expands with motor dropdown motion', (tester) async {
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

    final motion = tester.widget<SingleMotionBuilder>(
      find.byKey(CalendarMonthGrid.dropdownMotionKey),
    );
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

    await tester.tap(find.byTooltip('展开'));
    await tester.pump();

    expect(
      tester
          .widget<SingleMotionBuilder>(
            find.byKey(CalendarMonthGrid.dropdownMotionKey),
          )
          .value,
      1,
    );
  });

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
    expect(find.text('英语答辩'), findsOneWidget);
    expect(find.text('今天复盘'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    tester.widget<TextField>(find.byType(TextField)).focusNode?.unfocus();
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.text('今天复盘'), findsOneWidget);
    expect(find.text('英语答辩'), findsNothing);
  });
}

Widget _buildTestApp(Widget home, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      ...overrides,
    ],
    child: MaterialApp(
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
