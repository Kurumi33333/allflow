import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_task_list_section.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_page_body.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel.dart';
import 'package:allflow/features/navigation/presentation/widgets/main_navigation_shell.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_pool_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_space_card.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/shared_task_card.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/services/speech/speech_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'performance_test_harness.dart';

class _FakeAppDatabase extends AppDatabase {
  @override
  Future<void> close() async {}
}

class _FakeTodayTasksNotifier extends TodayTasksNotifier {
  _FakeTodayTasksNotifier(this._tasks);

  final List<Task> _tasks;

  @override
  Future<List<Task>> build() async => _tasks;
}

class _FakeSpacesNotifier extends SpacesNotifier {
  _FakeSpacesNotifier(this._spaces);

  final List<Space> _spaces;

  @override
  Future<List<Space>> build() async => _spaces;
}

class _FakePinnedSpaceIdsNotifier extends PinnedSpaceIdsNotifier {
  @override
  List<String> build() => const [];

  @override
  Future<void> toggle(String spaceId) async {}
}

class _FakeSharedTasksNotifier extends SharedTasksNotifier {
  _FakeSharedTasksNotifier([this._tasks = const []]);

  final List<SharedTask> _tasks;

  @override
  Future<List<SharedTask>> build() async => _tasks;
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

  testWidgets('inbox renders 1000 mock tasks within pump budget', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        const InboxPage(),
        overrides: [
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier(buildPerformanceTasks(1000)),
          ),
        ],
      ),
    );

    final result = await measureWidget(
      'inbox pump 1000 tasks',
      () => tester.pump(),
    );

    expect(result.elapsed, lessThan(PerformanceBudget.widgetHardLimit));
  });

  testWidgets('spaces renders 500 mock spaces within pump budget', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        const SpacesPage(),
        overrides: [
          spacesProvider.overrideWith(
            () => _FakeSpacesNotifier(buildPerformanceSpaces(500)),
          ),
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier(const <Task>[]),
          ),
          pinnedSpaceIdsProvider.overrideWith(
            _FakePinnedSpaceIdsNotifier.new,
          ),
          sharedTasksProvider.overrideWith(_FakeSharedTasksNotifier.new),
          pendingSpaceApplicationsProvider.overrideWith(
            (ref) => const Stream.empty(),
          ),
        ],
      ),
    );

    final result = await measureWidget(
      'spaces pump 500 spaces',
      () => tester.pump(),
    );

    expect(result.elapsed, lessThan(PerformanceBudget.widgetHardLimit));
  });

  testWidgets('spaces page lazily builds initial visible space cards', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        const SpacesPage(),
        overrides: [
          spacesProvider.overrideWith(
            () => _FakeSpacesNotifier(buildPerformanceSpaces(500)),
          ),
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier(const <Task>[]),
          ),
          pinnedSpaceIdsProvider.overrideWith(
            _FakePinnedSpaceIdsNotifier.new,
          ),
          sharedTasksProvider.overrideWith(_FakeSharedTasksNotifier.new),
          pendingSpaceApplicationsProvider.overrideWith(
            (ref) => const Stream.empty(),
          ),
        ],
      ),
    );
    await tester.pump();

    expect(
      find.byType(SpacesSpaceCard).evaluate().length,
      lessThan(PerformanceBudget.maxInitialVisibleRows),
    );
  });

  testWidgets('light shadows on cards and round buttons stay within budget', (
    tester,
  ) async {
    final baseline = await measureWidget(
      'shadow stress baseline',
      () async {
        await tester.pumpWidget(
          _buildTestApp(const _ShadowStressList(shadowsEnabled: false)),
        );
        await tester.pump();
      },
    );

    final shadowed = await measureWidget(
      'shadow stress enabled',
      () async {
        await tester.pumpWidget(
          _buildTestApp(const _ShadowStressList(shadowsEnabled: true)),
        );
        await tester.pump();
      },
    );

    final delta = shadowed.elapsed - baseline.elapsed;
    final baselineMicros = baseline.elapsed.inMicroseconds;
    final percent =
        baselineMicros <= 0 ? 0 : delta.inMicroseconds * 100 / baselineMicros;

    // ignore: avoid_print
    print(
      'shadow stress delta: ${delta.inMicroseconds / 1000}ms, '
      '${percent.toStringAsFixed(1)}%',
    );
    expect(shadowed.elapsed, lessThan(PerformanceBudget.widgetHardLimit));
  });

  testWidgets('calendar lazily builds 1000 task rows', (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        Scaffold(
          body: CalendarTaskListSection(
            tasks: buildPerformanceTasks(1000),
            now: DateTime(2026, 6, 3, 9),
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
            onTaskDelete: (_) {},
          ),
        ),
      ),
    );

    final result = await measureWidget(
      'calendar pump 1000 tasks',
      () => tester.pump(),
    );

    expect(
      find.byType(InboxTaskRow).evaluate().length,
      lessThan(PerformanceBudget.maxInitialVisibleRows),
    );
    expect(result.elapsed, lessThan(PerformanceBudget.widgetHardLimit));
  });

  testWidgets('shared pool lazily builds 500 task cards', (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        const SharedPoolPage(),
        overrides: [
          sharedTasksProvider.overrideWith(
            () => _FakeSharedTasksNotifier(
              buildPerformanceSharedTasks(500),
            ),
          ),
        ],
      ),
    );

    final result = await measureWidget(
      'shared pool pump 500 tasks',
      () => tester.pump(),
    );

    expect(
      find.byType(SharedTaskCard).evaluate().length,
      lessThan(PerformanceBudget.maxInitialVisibleRows),
    );
    expect(result.elapsed, lessThan(PerformanceBudget.widgetHardLimit));
  });

  testWidgets('settings opens preference detail pages within pump budget',
      (tester) async {
    for (final label in [
      '应用主题',
      '默认提醒',
      '通知测试',
      '每日摘要',
      'AI 解析隐私',
      '个人资料',
    ]) {
      final result = await measureWidget(
        'settings open $label',
        () async {
          await tester.pumpWidget(
            _buildTestApp(const SettingsPage(), key: UniqueKey()),
          );
          await tester.pump();
          final target = find.text(label);
          await tester.scrollUntilVisible(
            target,
            PerformanceBudget.settingsScrollDelta,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.ensureVisible(target);
          await tester.pump();
          await tester.tap(target);
          await tester.pump(AppMotion.pressMinVisible);
          await tester.pump(AppMotion.normal);
          await tester.pump();
          final navigator =
              tester.state<NavigatorState>(find.byType(Navigator).first);
          expect(navigator.canPop(), isTrue, reason: '$label should open');
        },
      );

      expect(result.elapsed, lessThan(PerformanceBudget.widgetHardLimit));
    }
  });

  testWidgets('settings back route exits with fast motion transition', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(const _SettingsRouteHost()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.arrow_back_ios_new));
    await tester.pump();
    expect(find.byType(SettingsPage), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsNothing);
  });

  testWidgets('capture input change stays within pump budget', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _buildTestApp(
        Scaffold(
          body: CapturePageBody(
            isDark: false,
            controller: controller,
            quickAddSubmitText: '智能创建任务',
            recognitionHint: '',
            hasRecognizedDueAt: false,
            onInputChanged: (_) {},
            onQuickAddSubmit: () {},
            onVoiceInputTap: () {},
            onPhotoTap: () {},
            onGalleryTap: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    final result = await measureWidget(
      'capture enter text',
      () async {
        await tester.enterText(find.byType(TextField).first, '明天交性能报告');
        await tester.pump();
      },
    );

    expect(result.elapsed, lessThan(PerformanceBudget.widgetHardLimit));
  });

  testWidgets('main navigation opens capture panel within pump budget', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(const _CapturePanelPerformanceHost()),
    );
    await tester.pump();

    final result = await measureWidget(
      'capture panel first frame',
      () async {
        await tester.tap(find.byKey(const Key('bottom-tab-capture')));
        await tester.pump();
      },
    );

    expect(
      find.byKey(const Key('captureQuickAddTextField')),
      findsOneWidget,
    );
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byType(ImageFiltered), findsNothing);
    expect(result.elapsed, lessThan(PerformanceBudget.widgetHardLimit));
  });
}

class _ShadowStressList extends StatelessWidget {
  const _ShadowStressList({required this.shadowsEnabled});

  final bool shadowsEnabled;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            for (var index = 0; index < 80; index += 1)
              AppCard(
                showShadow: shadowsEnabled,
                child: Row(
                  children: [
                    Expanded(child: Text('阴影性能 $index')),
                    for (final icon in [
                      AppIcons.search_outlined,
                      AppIcons.notifications_outlined,
                      AppIcons.chevron_right,
                    ])
                      AppIconButton(
                        icon: icon,
                        tooltip: '操作',
                        shadowEnabled: shadowsEnabled,
                        onPressed: () {},
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SettingsRouteHost extends StatelessWidget {
  const _SettingsRouteHost();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: IconButton(
          icon: Icon(AppIcons.settings_outlined),
          onPressed: () => Navigator.of(context).push(
            appSecondaryPageRoute(builder: (_) => const SettingsPage()),
          ),
        ),
      ),
    );
  }
}

class _CapturePanelPerformanceHost extends StatefulWidget {
  const _CapturePanelPerformanceHost();

  @override
  State<_CapturePanelPerformanceHost> createState() =>
      _CapturePanelPerformanceHostState();
}

class _CapturePanelPerformanceHostState
    extends State<_CapturePanelPerformanceHost> {
  var _created = false;
  var _visible = false;

  @override
  Widget build(BuildContext context) {
    return MainNavigationShell(
      selectedIndex: 0,
      pages: const [
        SizedBox.expand(),
        SizedBox.shrink(),
        SizedBox.shrink(),
        SizedBox.shrink(),
      ],
      onTabSelected: (_) {},
      onCaptureTap: () {
        setState(() {
          _created = true;
          _visible = true;
        });
      },
      onBackToHome: () {},
      capturePanelVisible: _visible,
      capturePanelDismissEnabled: true,
      onCaptureDismiss: () => setState(() => _visible = false),
      capturePanel: _created
          ? CapturePanel(
              isActive: _visible,
              onDestinationOpening: () => setState(() => _visible = false),
              speech: const _AvailableSpeech(),
            )
          : null,
      syncStatus: const SyncRuntimeStatus.idle(),
      hasPendingSharedTasks: false,
    );
  }
}

class _AvailableSpeech implements CaptureSpeechService {
  const _AvailableSpeech();

  @override
  bool get isListening => false;

  @override
  Future<bool> initialize() async => true;

  @override
  Future<bool> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
    ValueChanged<bool>? onListeningChanged,
    ValueChanged<String>? onError,
  }) async =>
      true;

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> cancelListening() async {}
}

Widget _buildTestApp(
  Widget home, {
  List<Override> overrides = const [],
  Key? key,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      appDatabaseProvider.overrideWithValue(_database),
      ...overrides,
    ],
    child: MaterialApp(
      key: key,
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
