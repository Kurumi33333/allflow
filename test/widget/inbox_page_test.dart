import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_inline_header_search.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_large_title_sliver_header.dart';
import 'package:allflow/shared/widgets/app_search_highlighted_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAppDatabase extends AppDatabase {
  @override
  Future<void> close() async {}
}

class _FakeTodayTasksNotifier extends TodayTasksNotifier {
  _FakeTodayTasksNotifier(this._initialTasks);

  final List<Task> _initialTasks;

  @override
  Future<List<Task>> build() async => _initialTasks;

  @override
  Future<Task> updateTask(Task task) async {
    final current = state.value ?? _initialTasks;
    state = AsyncValue.data([
      for (final item in current)
        if (item.id == task.id) task else item,
    ]);
    return task;
  }
}

class _FakeTaskActionsNotifier extends TaskActionsNotifier {
  static int setCompleteCallCount = 0;

  @override
  Future<void> setComplete(Task task, bool isCompleted) async {
    setCompleteCallCount += 1;
    final updatedTask = Task(
      id: task.id,
      userId: task.userId,
      title: task.title,
      dueAt: task.dueAt,
      courseId: task.courseId,
      courseName: task.courseName,
      isImportant: task.isImportant,
      isCompleted: isCompleted,
      status: isCompleted ? TaskStatus.completed : TaskStatus.pending,
      completedAt: isCompleted ? DateTime.now() : null,
      note: task.note,
      sourceId: task.sourceId,
      sourceText: task.sourceText,
      sharedTaskId: task.sharedTaskId,
      spaceId: task.spaceId,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );
    await ref.read(todayTasksProvider.notifier).updateTask(updatedTask);
  }
}

late SharedPreferences _prefs;
late AppDatabase _database;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
    _database = _FakeAppDatabase();
  });

  tearDownAll(() async {
    await _database.close();
  });

  group('InboxPage', () {
    setUp(() {
      _FakeTaskActionsNotifier.setCompleteCallCount = 0;
    });

    testWidgets('shows shared tasks removed', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const InboxPage()),
      );
      await tester.pump();
      expect(find.text('共享任务'), findsNothing);
      expect(find.byType(AppInlineHeaderSearch), findsOneWidget);
      expect(find.byType(AppLargeTitlePageScaffold), findsOneWidget);
      expect(find.byType(AppLargeTitleSliverHeader), findsOneWidget);
      expect(
        find.byKey(AppLargeTitlePageScaffold.contentMaskKey),
        findsOneWidget,
      );
      expect(
        find.byKey(AppLargeTitlePageScaffold.overlayChromeKey),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AppLargeTitlePageScaffold),
          matching: find.byType(ShaderMask),
        ),
        findsNothing,
      );
      final fade = find.byKey(AppLargeTitlePageScaffold.contentMaskKey);
      final solidFade =
          find.byKey(AppLargeTitlePageScaffold.contentFadeSolidKey);
      final fadeTail = find.byKey(AppLargeTitlePageScaffold.contentFadeTailKey);
      final largeTitle = find.descendant(
        of: find.byKey(AppLargeTitleSliverHeader.largeTitleKey),
        matching: find.text('收集箱'),
      );
      final maskContext = tester.element(
        find.byKey(AppLargeTitlePageScaffold.contentMaskKey),
      );
      expect(
        tester.getSize(fade).height,
        MediaQuery.paddingOf(maskContext).top +
            AppLargeTitleTokens.topFadeOverlayExtent,
      );
      expect(tester.getSize(solidFade).width, tester.getSize(fade).width);
      expect(tester.getSize(fadeTail).width, tester.getSize(fade).width);
      expect(
        tester.getRect(fadeTail).bottom,
        lessThanOrEqualTo(tester.getRect(largeTitle).top),
      );
      final tailDecoration =
          tester.widget<DecoratedBox>(fadeTail).decoration as BoxDecoration;
      final tailGradient = tailDecoration.gradient as LinearGradient;
      expect(tailGradient.colors.first.a, 1);
      expect(tailGradient.colors.last.a, 0);
    });

    testWidgets('shows global inbox statistics and keeps them during search', (
      tester,
    ) async {
      final now = DateTime.now();
      final tasks = [
        Task(
          id: 'overdue',
          userId: 'user-1',
          title: '逾期任务',
          dueAt: now.subtract(const Duration(days: 1)),
        ),
        Task(
          id: 'today',
          userId: 'user-1',
          title: '今天任务',
          dueAt: DateTime(now.year, now.month, now.day, 23, 59),
        ),
        Task(
          id: 'future',
          userId: 'user-1',
          title: '未来任务',
          dueAt: now.add(const Duration(days: 1)),
        ),
      ];

      await tester.pumpWidget(
        _buildTestApp(
          const InboxPage(),
          overrides: [
            todayTasksProvider
                .overrideWith(() => _FakeTodayTasksNotifier(tasks)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final headerSubtitle = find.descendant(
        of: find.byKey(AppLargeTitleSliverHeader.subtitleKey),
        matching: find.text('1 逾期 · 1 今天 · 3 待完成'),
      );
      expect(headerSubtitle, findsOneWidget);

      await tester.tap(find.byTooltip('搜索'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '今天任务');
      await tester.pump(const Duration(milliseconds: 350));

      expect(headerSubtitle, findsOneWidget);
      expect(find.text('未来任务'), findsNothing);
    });

    testWidgets('does not show removed tasks header and ai capture entry',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const InboxPage()),
      );
      await tester.pump();
      expect(find.text('任务列表'), findsNothing);
      expect(find.text('AI 捕获'), findsNothing);
    });

    testWidgets('scroll collapses large title without blocking task list', (
      tester,
    ) async {
      final now = DateTime.now();
      final tasks = [
        for (var index = 0; index < 20; index++)
          Task(
            id: 'task-$index',
            userId: 'user-1',
            title: '任务 $index',
            dueAt: now.add(Duration(days: index + 1)),
          ),
      ];

      await tester.pumpWidget(
        _buildTestApp(
          const InboxPage(),
          overrides: [
            todayTasksProvider
                .overrideWith(() => _FakeTodayTasksNotifier(tasks)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
      await tester.pump();

      expect(
        _largeTitleOpacity(
          tester,
          AppLargeTitleSliverHeader.largeTitleKey,
        ),
        0,
      );
      expect(
        _largeTitleOpacity(
          tester,
          AppLargeTitleSliverHeader.navTitleKey,
        ),
        1,
      );
      final tailDecoration = tester
          .widget<DecoratedBox>(
            find.byKey(AppLargeTitlePageScaffold.contentFadeTailKey),
          )
          .decoration as BoxDecoration;
      final tailGradient = tailDecoration.gradient as LinearGradient;
      expect(tailGradient.colors.first.a, 1);
      expect(tailGradient.colors.last.a, 0);
      expect(find.text('任务 0'), findsOneWidget);
    });

    testWidgets('inline search matches title, course, note and source', (
      tester,
    ) async {
      final tasks = [
        Task(
          id: 'task-1',
          userId: 'user-1',
          title: '考试',
          dueAt: DateTime(2026, 5, 31, 16),
          courseName: '英语',
          note: '高数重点',
        ),
        Task(
          id: 'task-2',
          userId: 'user-1',
          title: '交作业',
          dueAt: DateTime(2026, 5, 31, 18),
          sourceText: '英语阅读',
        ),
        Task(
          id: 'task-3',
          userId: 'user-1',
          title: '背单词',
          dueAt: DateTime(2026, 5, 31, 20),
          note: '英语提交',
        ),
      ];

      await tester.pumpWidget(
        _buildTestApp(
          const InboxPage(),
          overrides: [
            todayTasksProvider
                .overrideWith(() => _FakeTodayTasksNotifier(tasks)),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('搜索'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '英语');
      await tester.pump(
        AppActionTokens.inlineSearchDebounce + const Duration(milliseconds: 1),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('考试'), findsOneWidget);
      expect(find.text('交作业'), findsOneWidget);
      expect(find.text('背单词'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '');
      tester.widget<TextField>(find.byType(TextField)).focusNode?.unfocus();
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsNothing);
      expect(find.text('交作业'), findsOneWidget);
      expect(find.text('考试'), findsOneWidget);
      expect(find.text('背单词'), findsOneWidget);
    });

    testWidgets('inline search fuzzy matches and highlights title characters', (
      tester,
    ) async {
      final task = Task(
        id: 'badminton',
        userId: 'user-1',
        title: '打羽毛球',
        dueAt: DateTime(2026, 5, 31, 18),
      );

      await tester.pumpWidget(
        _buildTestApp(
          const InboxPage(),
          overrides: [
            todayTasksProvider
                .overrideWith(() => _FakeTodayTasksNotifier([task])),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('搜索'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '打球');
      await tester.pump(
        AppActionTokens.inlineSearchDebounce + const Duration(milliseconds: 1),
      );
      await tester.pumpAndSettle();

      expect(find.text('打羽毛球'), findsOneWidget);
      final highlightFinder = find.byWidgetPredicate(
        (widget) => widget is AppSearchHighlightedText && widget.text == '打羽毛球',
      );
      final highlight = tester.widget<AppSearchHighlightedText>(
        highlightFinder,
      );
      expect(highlight.query, '打球');

      final highlightedText = tester.widget<Text>(
        find.descendant(
          of: highlightFinder,
          matching: find.byType(Text),
        ),
      );
      final spans =
          (highlightedText.textSpan! as TextSpan).children!.cast<TextSpan>();
      expect(
        spans
            .where((span) =>
                span.style?.backgroundColor != null ||
                span.style?.background != null)
            .length,
        2,
      );
    });

    testWidgets('does not keep legacy top inset below large title header', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildTestApp(const InboxPage()),
      );
      await tester.pump();
      final contentPadding = tester.widget<SliverPadding>(
        find.byWidgetPredicate(
          (widget) =>
              widget is SliverPadding &&
              widget.padding ==
                  EdgeInsets.fromLTRB(
                    AppSpacing.none,
                    AppSpacing.sm,
                    AppSpacing.none,
                    AppSpacing.todayCaptureScrollBottom,
                  ),
        ),
      );

      expect(contentPadding.padding, isA<EdgeInsets>());
    });

    testWidgets('preserves safe-area padding for large title header', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildTestApp(
          MediaQuery(
            data: const MediaQueryData(
              padding: EdgeInsets.only(top: 24),
            ),
            child: const InboxPage(),
          ),
        ),
      );
      await tester.pump();

      final scrollContext = tester.element(find.byType(CustomScrollView));
      expect(MediaQuery.paddingOf(scrollContext).top, 24);

      final contentPadding = tester.widget<SliverPadding>(
        find.byWidgetPredicate(
          (widget) =>
              widget is SliverPadding &&
              widget.padding ==
                  EdgeInsets.fromLTRB(
                    AppSpacing.none,
                    AppSpacing.sm,
                    AppSpacing.none,
                    AppSpacing.todayCaptureScrollBottom,
                  ),
        ),
      );
      expect(contentPadding.padding, isA<EdgeInsets>());
    });

    testWidgets(
        'completion message auto dismisses even with accessible navigation', (
      tester,
    ) async {
      final task = Task(
        id: 'task-1',
        userId: 'user-1',
        title: '完成报告',
        dueAt: DateTime(2026, 5, 28, 10),
      );

      await tester.pumpWidget(
        _buildTestApp(
          MediaQuery(
            data: const MediaQueryData(accessibleNavigation: true),
            child: const InboxPage(),
          ),
          overrides: [
            todayTasksProvider
                .overrideWith(() => _FakeTodayTasksNotifier([task])),
            taskActionsProvider.overrideWith(_FakeTaskActionsNotifier.new),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.bySemanticsLabel('标记为已完成'));
      await tester.pump();

      expect(find.text('「完成报告」已完成'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));

      expect(find.text('「完成报告」已完成'), findsNothing);
    });

    testWidgets('completion undo action uses vivid primary color', (
      tester,
    ) async {
      final task = Task(
        id: 'task-undo-color',
        userId: 'user-1',
        title: '撤销颜色',
        dueAt: DateTime(2026, 5, 28, 10),
      );

      await tester.pumpWidget(
        _buildTestApp(
          const InboxPage(),
          overrides: [
            todayTasksProvider
                .overrideWith(() => _FakeTodayTasksNotifier([task])),
            taskActionsProvider.overrideWith(_FakeTaskActionsNotifier.new),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.bySemanticsLabel('标记为已完成'));
      await tester.pump();

      final actionContext = tester.element(find.text('撤销'));
      expect(
        Theme.of(actionContext).snackBarTheme.actionTextColor,
        AppColors.primary,
      );

      await tester.pumpAndSettle();
    });

    testWidgets('ignores repeated complete taps while update is pending',
        (tester) async {
      final task = Task(
        id: 'task-repeat',
        userId: 'user-1',
        title: '重复点击',
        dueAt: DateTime(2026, 5, 28, 10),
      );

      await tester.pumpWidget(
        _buildTestApp(
          const InboxPage(),
          overrides: [
            todayTasksProvider
                .overrideWith(() => _FakeTodayTasksNotifier([task])),
            taskActionsProvider.overrideWith(_FakeTaskActionsNotifier.new),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final completeFinder = find.bySemanticsLabel('标记为已完成');
      final tapPoint = tester.getCenter(completeFinder);
      await tester.tapAt(tapPoint);
      await tester.tapAt(tapPoint);
      await tester.tapAt(tapPoint);
      await tester.pumpAndSettle();

      expect(_FakeTaskActionsNotifier.setCompleteCallCount, 1);
    });
  });
}

double _largeTitleOpacity(WidgetTester tester, Key key) {
  final text = find.descendant(
    of: find.byKey(key),
    matching: find.byType(Text),
  );
  if (text.evaluate().isEmpty) return 0;
  return tester.widget<Text>(text).style?.color?.a ?? 1;
}

Widget _buildTestApp(Widget home, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      appDatabaseProvider.overrideWithValue(_database),
      todayTasksProvider.overrideWith(() => _FakeTodayTasksNotifier(const [])),
      ...overrides,
    ],
    child: MaterialApp(
      theme: AppTheme.light,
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
