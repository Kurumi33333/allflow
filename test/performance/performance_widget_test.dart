import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_page_body.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel.dart';
import 'package:allflow/features/navigation/presentation/widgets/main_navigation_shell.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_space_card.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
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
        ],
      ),
    );
    await tester.pump();

    expect(
      find.byType(SpacesSpaceCard).evaluate().length,
      lessThan(PerformanceBudget.maxInitialVisibleRows),
    );
  });

  testWidgets('settings opens preference detail pages within pump budget',
      (tester) async {
    await tester.pumpWidget(_buildTestApp(const SettingsPage()));
    await tester.pumpAndSettle();

    final result = await measureWidget(
      'settings preference detail pages',
      () async {
        await tester.tap(find.text('应用主题'));
        await tester.pump();
        await tester.tap(find.byTooltip('返回').last);
        await tester.pump();
        await tester.tap(find.text('默认提醒'));
        await tester.pump();
        await tester.tap(find.byTooltip('返回').last);
        await tester.pump();
        await tester.tap(find.text('AI 解析隐私'));
        await tester.pump();
        await tester.tap(find.byTooltip('返回').last);
        await tester.pump();
        await tester.tap(find.text('个人资料'));
        await tester.pump();
      },
    );

    expect(result.elapsed, lessThan(PerformanceBudget.widgetHardLimit));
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
  Future<void> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
  }) async {}

  @override
  Future<void> stopListening() async {}
}

Widget _buildTestApp(Widget home, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      appDatabaseProvider.overrideWithValue(_database),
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
