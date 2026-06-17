import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/features/auth/presentation/pages/register_page.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heat_day_cell.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heatmap_style.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_grid.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_draft_card.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_actions.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_embedded_grid_view.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_edge_fade_overlay.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:allflow/features/auth/presentation/pages/onboarding_page.dart';
import 'package:allflow/features/auth/presentation/pages/login_page.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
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
    expect(find.text('掌控你的工作与生活节奏'), findsOneWidget);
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
    expect(find.text('设置你的 allflow 资料'), findsOneWidget);
    expect(find.text('已有账号？去登录'), findsOneWidget);
  });

  testWidgets('Today page renders Chinese copy', (tester) async {
    await tester.pumpWidget(_buildTestApp(const InboxPage()));
    await tester.pumpAndSettle();

    expect(find.text('待办任务'), findsNothing);
    expect(find.text('共享任务'), findsNothing);
    expect(find.text('今日待办'), findsNothing);
    expect(find.text('任务列表'), findsNothing);
    expect(find.text('AI 捕获'), findsNothing);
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
    expect(find.text('月视图'), findsNothing);
    expect(find.byTooltip('搜索'), findsOneWidget);
    expect(find.byType(AppHeaderRoundIconAction), findsOneWidget);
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
    expect(find.byType(AppHeaderRoundIconAction), findsNWidgets(3));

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

  testWidgets('Collapsed calendar shows weekdays and no date subtitle', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        const _CalendarMonthGridHarness(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('周一'), findsOneWidget);
    expect(find.text('周日'), findsOneWidget);
    expect(find.text('5月20日'), findsNothing);
  });

  testWidgets('Calendar grid floats without a raised card shell', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        const _CalendarMonthGridHarness(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(CalendarMonthGrid),
        matching: find.byType(AppCard),
      ),
      findsNothing,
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

  testWidgets('Calendar expand button uses a single down chevron', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        const _CalendarMonthGridHarness(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('展开'), findsOneWidget);
    expect(find.byIcon(AppIcons.keyboard_arrow_down), findsOneWidget);
    expect(find.byIcon(SolarIconsBold.doubleAltArrowDown), findsNothing);
  });

  testWidgets('Empty calendar days use a quiet transparent surface', (
    tester,
  ) async {
    final colors = resolveCalendarHeatColors(
      isDark: false,
      isInVisibleMonth: true,
      isSelected: false,
      isToday: false,
      count: 0,
      maxCount: 4,
    );

    expect(colors.background, Colors.transparent);
    expect(colors.border, Colors.transparent);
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
    final task = Task(
      id: 'task_1',
      userId: 'user_1',
      title: '测试任务',
      dueAt: DateTime(2026, 5, 27, 17),
      note: '这是一条备注',
      sourceText: '原文内容',
    );
    await tester.pumpWidget(
      _buildTestApp(
        EditTaskPage(
          key: const ValueKey('edit_task_field_labels'),
          task: task,
          aiRawResponse: '{"title":"测试任务"}',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('编辑任务'), findsOneWidget);
    expect(find.text('截止时间'), findsOneWidget);
    expect(find.text('提醒'), findsOneWidget);
    expect(find.text('输入任务标题'), findsOneWidget);
    expect(find.byType(AppGlassAppBar), findsOneWidget);
    expect(find.byTooltip('保存'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNothing);
    expect(find.text('查看返回值'), findsNothing);
    expect(find.text('查看识别结果'), findsOneWidget);
  });

  testWidgets('Edit task page source actions follow visibility rules', (
    tester,
  ) async {
    final sourceOnlyTask = Task(
      id: 'task_source',
      userId: 'user_1',
      title: '有原文',
      dueAt: DateTime(2026, 5, 27, 17),
      sourceText: '原文内容',
    );
    await tester.pumpWidget(
      _buildTestApp(
        EditTaskPage(
          key: const ValueKey('source_only_edit_page'),
          task: sourceOnlyTask,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('查看原文'), findsOneWidget);
    expect(find.text('查看识别结果'), findsNothing);

    final aiOnlyTask = Task(
      id: 'task_ai',
      userId: 'user_1',
      title: '有识别结果',
      dueAt: DateTime(2026, 5, 27, 17),
    );
    await tester.pumpWidget(
      _buildTestApp(
        EditTaskPage(
          key: const ValueKey('ai_only_edit_page'),
          task: aiOnlyTask,
          aiRawResponse: '{"ok":true}',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('查看原文'), findsNothing);
    expect(find.text('查看识别结果'), findsOneWidget);

    final emptyTask = Task(
      id: 'task_empty',
      userId: 'user_1',
      title: '无来源信息',
      dueAt: DateTime(2026, 5, 27, 17),
    );
    await tester.pumpWidget(
      _buildTestApp(
        EditTaskPage(
          key: const ValueKey('empty_edit_page'),
          task: emptyTask,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('查看原文'), findsNothing);
    expect(find.text('查看识别结果'), findsNothing);
  });

  testWidgets('Edit task page toggles important and completed without crash', (
    tester,
  ) async {
    final task = Task(
      id: 'toggle_task',
      userId: 'user_1',
      title: '开关测试',
      dueAt: DateTime(2026, 5, 27, 17),
    );

    await tester.pumpWidget(
      _buildTestApp(
        EditTaskPage(
          key: const ValueKey('toggle_edit_page'),
          task: task,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(find.byType(Switch).at(0)).value, false);
    expect(tester.widget<Switch>(find.byType(Switch).at(1)).value, false);

    await tester.tap(find.byType(Switch).at(0));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.widget<Switch>(find.byType(Switch).at(0)).value, true);

    await tester.tap(find.byType(Switch).at(1));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.widget<Switch>(find.byType(Switch).at(1)).value, true);
  });

  testWidgets('EditTaskRow taps work across left center and right',
      (tester) async {
    var tapCount = 0;
    await tester.pumpWidget(
      _buildTestApp(
        Material(
          child: EditTaskRow(
            isDark: false,
            icon: Icons.calendar_today_outlined,
            label: '截止时间',
            value: '今天 17:00',
            onTap: () => tapCount++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final rect = tester.getRect(find.byType(EditTaskRow));
    await tester.tapAt(Offset(rect.left + 12, rect.center.dy));
    await tester.pump();
    await tester.tapAt(Offset(rect.center.dx, rect.center.dy));
    await tester.pump();
    await tester.tapAt(Offset(rect.right - 12, rect.center.dy));
    await tester.pump();

    expect(tapCount, 3);
  });

  testWidgets('Review drafts page renders Chinese actions', (tester) async {
    await tester.pumpWidget(_buildTestApp(const ReviewDraftsPage()));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewDraftsPage), findsOneWidget);
    expect(find.byType(AppGlassAppBar), findsOneWidget);
    expect(find.text('确认草稿'), findsOneWidget);
    expect(find.text('加入我的待办'), findsOneWidget);
    expect(find.text('发布到空间'), findsOneWidget);
    expect(find.text('返回值'), findsOneWidget);
  });

  testWidgets('Review drafts header actions align with close control', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(const ReviewDraftsPage()));
    await tester.pumpAndSettle();

    final closeRect = tester.getRect(find.byTooltip('关闭'));
    final sourceRect = tester.getRect(_appButtonWithLabel('原始'));
    final responseRect = tester.getRect(_appButtonWithLabel('返回值'));
    final countRect = tester.getRect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('AI 从文本中识别出'),
      ),
    );

    expect(
      sourceRect.center.dy,
      moreOrLessEquals(closeRect.center.dy, epsilon: precisionErrorTolerance),
    );
    expect(
      responseRect.center.dy,
      moreOrLessEquals(closeRect.center.dy, epsilon: precisionErrorTolerance),
    );
    expect(
      countRect.center.dy,
      moreOrLessEquals(closeRect.center.dy, epsilon: precisionErrorTolerance),
    );
    expect(responseRect.right, lessThan(closeRect.left));
    expect(
      closeRect.left - responseRect.right,
      greaterThanOrEqualTo(AppSpacing.sm),
    );
    expect(
      sourceRect.height,
      lessThanOrEqualTo(AppActionTokens.iconBtnSizeMd),
    );
    expect(
        sourceRect.height,
        greaterThanOrEqualTo(
          AppActionTokens.buttonHeight(AppActionSize.sm),
        ));
    expect(
      responseRect.height,
      lessThanOrEqualTo(AppActionTokens.iconBtnSizeMd),
    );
    expect(
        responseRect.height,
        greaterThanOrEqualTo(
          AppActionTokens.buttonHeight(AppActionSize.sm),
        ));
  });

  testWidgets('Review drafts bottom actions use tokenized fade background', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(_reviewDraftsActionsHarness(false)));

    final decoration = _reviewDraftsActionsDecoration(tester);
    final gradient = decoration.gradient as LinearGradient;

    expect(decoration.color, isNull);
    expect(decoration.boxShadow, isNull);
    expect(gradient.begin, Alignment.topCenter);
    expect(gradient.end, Alignment.bottomCenter);
    expect(gradient.stops, AppPageLayoutTokens.bottomActionFadeStops);
    expect(
      AppPageLayoutTokens.bottomActionFadeStops,
      AppPageLayoutTokens.edgeFadeStops,
    );
    expect(AppPageLayoutTokens.bottomActionFadeTopOpacity, 0.0);
    expect(AppPageLayoutTokens.bottomActionFadeMiddleOpacity, 0.72);
    expect(AppPageLayoutTokens.bottomActionFadeBottomOpacity, 0.92);
    expect(
      AppPageLayoutTokens.bottomActionFadeBottomOpacity,
      AppPageLayoutTokens.topActionFadeTopOpacity,
    );
    expect(
      AppPageLayoutTokens.bottomActionFadeMiddleOpacity,
      AppPageLayoutTokens.topActionFadeMiddleOpacity,
    );
    expect(
      AppPageLayoutTokens.bottomActionFadeTopOpacity,
      AppPageLayoutTokens.topActionFadeBottomOpacity,
    );
    expect(
      AppPageLayoutTokens.bottomActionFadeTopOpacity,
      lessThan(AppPageLayoutTokens.bottomActionFadeBottomOpacity),
    );
    expect(gradient.colors, [
      AppColors.surfaceRaised.withValues(
        alpha: AppPageLayoutTokens.bottomActionFadeTopOpacity,
      ),
      AppColors.surfaceRaised.withValues(
        alpha: AppPageLayoutTokens.bottomActionFadeMiddleOpacity,
      ),
      AppColors.surfaceRaised.withValues(
        alpha: AppPageLayoutTokens.bottomActionFadeBottomOpacity,
      ),
    ]);
  });

  testWidgets('Review drafts bottom actions use dark fade background', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(_reviewDraftsActionsHarness(true)));

    final decoration = _reviewDraftsActionsDecoration(tester);
    final gradient = decoration.gradient as LinearGradient;

    expect(gradient.colors, [
      AppColors.darkSurfaceRaised.withValues(
        alpha: AppPageLayoutTokens.bottomActionFadeTopOpacity,
      ),
      AppColors.darkSurfaceRaised.withValues(
        alpha: AppPageLayoutTokens.bottomActionFadeMiddleOpacity,
      ),
      AppColors.darkSurfaceRaised.withValues(
        alpha: AppPageLayoutTokens.bottomActionFadeBottomOpacity,
      ),
    ]);
  });

  testWidgets('Review drafts bottom actions float over draft list', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(const ReviewDraftsPage()));
    await tester.pumpAndSettle();

    expect(
      find.ancestor(
        of: find.byType(ReviewDraftsActions),
        matching: find.byType(Positioned),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Review drafts top header uses tokenized fade overlay', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(const ReviewDraftsPage()));
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    final pageContext = tester.element(find.byType(ReviewDraftsPage));
    final listView = tester.widget<ListView>(find.byType(ListView));
    final listPadding = listView.padding! as EdgeInsets;
    final container = tester.widget<Container>(
      find.byKey(AppEdgeFadeOverlay.scaffoldKey),
    );
    final decoration = container.decoration! as BoxDecoration;
    final gradient = decoration.gradient as LinearGradient;

    expect(scaffold.extendBodyBehindAppBar, true);
    expect(find.byKey(AppEdgeFadeOverlay.appBarKey), findsNothing);
    expect(
      tester.getSize(find.byKey(AppEdgeFadeOverlay.scaffoldKey)).height,
      AppPageLayoutTokens.topActionFadeHeight(
        pageContext,
        extendBodyBehindAppBar: true,
      ),
    );
    expect(
      listPadding.top,
      AppPageLayoutTokens.appBarHeaderActionContentInset(pageContext),
    );
    expect(decoration.color, isNull);
    expect(decoration.boxShadow, isNull);
    expect(gradient.begin, Alignment.topCenter);
    expect(gradient.end, Alignment.bottomCenter);
    expect(gradient.stops, AppPageLayoutTokens.topActionFadeStops);
    expect(AppPageLayoutTokens.topActionFadeTopOpacity, 0.92);
    expect(AppPageLayoutTokens.topActionFadeMiddleOpacity, 0.72);
    expect(AppPageLayoutTokens.topActionFadeBottomOpacity, 0.0);
    expect(AppPageLayoutTokens.topActionFadeTopOpacity, lessThan(1.0));
    expect(
      AppPageLayoutTokens.topActionFadeBottomOpacity,
      lessThan(AppPageLayoutTokens.topActionFadeTopOpacity),
    );
    expect(gradient.colors, [
      AppColors.background.withValues(
        alpha: AppPageLayoutTokens.topActionFadeTopOpacity,
      ),
      AppColors.background.withValues(
        alpha: AppPageLayoutTokens.topActionFadeMiddleOpacity,
      ),
      AppColors.background.withValues(
        alpha: AppPageLayoutTokens.topActionFadeBottomOpacity,
      ),
    ]);
    expect(
      find.ancestor(
        of: find.byKey(AppEdgeFadeOverlay.scaffoldKey),
        matching: find.byType(Positioned),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Review draft cards render without shadows', (tester) async {
    await tester.pumpWidget(_buildTestApp(_reviewDraftCardHarness()));
    await tester.pumpAndSettle();

    final cardDecorations = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(ReviewDraftCard),
            matching: find.byType(Container),
          ),
        )
        .map((container) => container.decoration)
        .whereType<ShapeDecoration>();

    expect(cardDecorations, isNotEmpty);
    expect(cardDecorations.every((decoration) => decoration.shadows == null),
        true);
  });
}

Finder _appButtonWithLabel(String label) {
  return find.byWidgetPredicate(
    (widget) => widget is AppButton && widget.label == label,
  );
}

Widget _reviewDraftsActionsHarness(bool isDark) {
  return Builder(
    builder: (context) => ReviewDraftsActions(
      isDark: isDark,
      draftCount: 1,
      l10n: context.l10n,
      onAddToTodo: () {},
      onPostToSpace: () {},
    ),
  );
}

BoxDecoration _reviewDraftsActionsDecoration(WidgetTester tester) {
  final container = tester.widget<Container>(
    find
        .descendant(
          of: find.byType(ReviewDraftsActions),
          matching: find.byType(Container),
        )
        .first,
  );
  return container.decoration! as BoxDecoration;
}

Widget _reviewDraftCardHarness() {
  return Scaffold(
    body: Center(
      child: SizedBox(
        width: 420,
        child: ReviewDraftCard(
          task: Task(
            id: 'draft_shadow',
            userId: 'user_1',
            title: '阴影测试',
            dueAt: DateTime(2026, 6, 17, 23, 59),
          ),
          isDark: false,
          confidence: '高置信度',
          confidenceColor: AppColors.primary,
          onDelete: () {},
          onToggleImportant: (_) {},
          onOpen: () {},
          onPickDate: () {},
          onPickTime: () {},
        ),
      ),
    ),
  );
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
