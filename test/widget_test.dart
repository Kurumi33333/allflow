import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/features/auth/presentation/pages/register_page.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heat_day_cell.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_grid.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/shared/widgets/app_embedded_grid_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:allflow/features/auth/presentation/pages/onboarding_page.dart';
import 'package:allflow/features/auth/presentation/pages/login_page.dart';
import 'package:allflow/features/home/presentation/pages/today_page.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

late SharedPreferences _prefs;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('Onboarding page renders Chinese copy', (tester) async {
    await tester.pumpWidget(_buildTestApp(const OnboardingPage()));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text('掌控你的校园节奏'), findsOneWidget);
    expect(find.text('开始使用'), findsOneWidget);
  });

  testWidgets('Login page renders Chinese validation messages', (tester) async {
    await tester.pumpWidget(_buildTestApp(const LoginPage()));
    await tester.pumpAndSettle();

    expect(find.text('登录'), findsOneWidget);
    expect(find.text('创建账号'), findsOneWidget);

    await tester.tap(find.text('登录'));
    await tester.pumpAndSettle();

    expect(find.text('请输入邮箱。'), findsOneWidget);
    expect(find.text('请输入密码。'), findsOneWidget);
  });

  testWidgets('Register page renders Chinese form copy', (tester) async {
    await tester.pumpWidget(_buildTestApp(const RegisterPage()));
    await tester.pumpAndSettle();

    expect(find.text('创建账号'), findsNWidgets(2));
    expect(find.text('设置你的 CampusTodo 资料'), findsOneWidget);
    expect(find.text('已有账号？去登录'), findsOneWidget);
  });

  testWidgets('Today page renders Chinese copy', (tester) async {
    await tester.pumpWidget(_buildTestApp(const TodayPage()));
    await tester.pumpAndSettle();

    expect(find.text('今日任务'), findsWidgets);
    expect(find.text('共享任务'), findsWidgets);
    expect(find.text('任务列表'), findsOneWidget);
    expect(find.text('AI 捕获'), findsOneWidget);
  });

  testWidgets('Capture page renders Chinese options', (tester) async {
    await tester.pumpWidget(_buildTestApp(const CapturePage()));
    await tester.pumpAndSettle();

    expect(find.byType(CapturePage), findsOneWidget);
    expect(find.byTooltip('语音输入'), findsOneWidget);
    expect(find.byTooltip('拍照'), findsOneWidget);
    expect(find.byTooltip('相册'), findsOneWidget);
  });

  testWidgets('Calendar page renders Chinese shell', (tester) async {
    await tester.pumpWidget(_buildTestApp(const CalendarPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(CalendarPage), findsOneWidget);
    expect(find.text('月视图'), findsOneWidget);
  });

  testWidgets('Collapsed calendar keeps grid stable when selecting day', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        const _CalendarMonthGridHarness(),
      ),
    );
    await tester.pumpAndSettle();

    final initialGrid = tester.widget<GridView>(
      find.descendant(
        of: find.byType(AppEmbeddedGridView),
        matching: find.byType(GridView),
      ),
    );
    expect(initialGrid.key, isA<ValueKey>());

    await tester.tap(find.text('21'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(initialGrid.key!),
      findsAtLeastNWidgets(1),
    );
  });

  testWidgets('Embedded calendar grid opts out of nested scroll defaults', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        const _CalendarMonthGridHarness(),
      ),
    );
    await tester.pumpAndSettle();

    final grid = tester.widget<GridView>(find.byType(GridView));
    expect(grid.primary, false);
    expect(grid.shrinkWrap, true);
    expect(grid.padding, EdgeInsets.zero);
    expect(grid.physics, isA<NeverScrollableScrollPhysics>());
  });

  testWidgets('Collapsed calendar remains compact after expand-collapse cycle',
      (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        const _CalendarMonthGridToggleHarness(),
      ),
    );
    await tester.pumpAndSettle();

    final initialHeight = tester.getSize(find.byType(CalendarMonthGrid)).height;
    expect(initialHeight, lessThan(280));

    await tester.tap(find.text('toggle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('toggle'));
    await tester.pumpAndSettle();

    final finalHeight = tester.getSize(find.byType(CalendarMonthGrid)).height;
    expect((finalHeight - initialHeight).abs(), lessThan(1));
  });

  testWidgets('Expanded calendar renders sliding day cell content',
      (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        SingleChildScrollView(
          child: SizedBox(
            height: 760,
            child: Material(
              child: CalendarMonthGrid(
                visibleMonth: DateTime(2026, 5),
                selectedDate: DateTime(2026, 5, 20),
                today: DateTime(2026, 5, 22),
                localeTag: 'zh-CN',
                taskCounts: {},
                isExpanded: true,
                onSelectDate: _noopSelectDate,
                onMonthChanged: _noopMonthChanged,
                onToggleExpanded: _noopToggleExpanded,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CalendarHeatDayCell), findsWidgets);
  });

  testWidgets('Edit task page renders Chinese field labels', (tester) async {
    await tester.pumpWidget(_buildTestApp(const EditTaskPage()));
    await tester.pumpAndSettle();

    expect(find.text('编辑任务'), findsOneWidget);
    expect(find.text('截止时间'), findsOneWidget);
    expect(find.text('提醒'), findsOneWidget);
    expect(find.text('输入任务标题'), findsOneWidget);
  });

  testWidgets('Review drafts page renders Chinese actions', (tester) async {
    await tester.pumpWidget(_buildTestApp(const ReviewDraftsPage()));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewDraftsPage), findsOneWidget);
    expect(find.text('确认草稿'), findsOneWidget);
    expect(find.text('加入我的待办'), findsOneWidget);
    expect(find.text('发布到空间'), findsOneWidget);
    expect(find.text('查看AI返回'), findsOneWidget);
  });
}

class _CalendarMonthGridHarness extends StatefulWidget {
  const _CalendarMonthGridHarness();

  @override
  State<_CalendarMonthGridHarness> createState() =>
      _CalendarMonthGridHarnessState();
}

class _CalendarMonthGridHarnessState extends State<_CalendarMonthGridHarness> {
  DateTime _selectedDate = DateTime(2026, 5, 20);

  @override
  Widget build(BuildContext context) {
    return Material(
      child: CalendarMonthGrid(
        visibleMonth: DateTime(2026, 5),
        selectedDate: _selectedDate,
        today: DateTime(2026, 5, 22),
        localeTag: 'zh-CN',
        taskCounts: const {},
        isExpanded: false,
        onSelectDate: (date) => setState(() => _selectedDate = date),
        onMonthChanged: (_) {},
        onToggleExpanded: () {},
      ),
    );
  }
}

class _CalendarMonthGridToggleHarness extends StatefulWidget {
  const _CalendarMonthGridToggleHarness();

  @override
  State<_CalendarMonthGridToggleHarness> createState() =>
      _CalendarMonthGridToggleHarnessState();
}

class _CalendarMonthGridToggleHarnessState
    extends State<_CalendarMonthGridToggleHarness> {
  DateTime _selectedDate = DateTime(2026, 5, 20);
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: SingleChildScrollView(
        child: Column(
          children: [
            TextButton(
              onPressed: () => setState(() => _isExpanded = !_isExpanded),
              child: const Text('toggle'),
            ),
            CalendarMonthGrid(
              visibleMonth: DateTime(2026, 5),
              selectedDate: _selectedDate,
              today: DateTime(2026, 5, 22),
              localeTag: 'zh-CN',
              taskCounts: const {},
              isExpanded: _isExpanded,
              onSelectDate: (date) => setState(() => _selectedDate = date),
              onMonthChanged: (_) {},
              onToggleExpanded: () =>
                  setState(() => _isExpanded = !_isExpanded),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildTestApp(Widget home) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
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

void _noopSelectDate(DateTime date) {}

void _noopMonthChanged(DateTime month) {}

void _noopToggleExpanded() {}
