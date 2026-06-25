import 'package:allflow/core/config/supabase_config.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel.dart';
import 'package:allflow/features/auth/presentation/pages/login_page.dart';
import 'package:allflow/features/auth/presentation/pages/onboarding_page.dart';
import 'package:allflow/features/auth/presentation/pages/register_page.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/navigation/presentation/widgets/main_navigation_shell.dart';
import 'package:allflow/features/onboarding/presentation/pages/permission_guide_page.dart';
import 'package:allflow/features/profile/presentation/pages/profile_page.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_pool_page.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_task_edit_page.dart';
import 'package:allflow/features/spaces/presentation/pages/space_detail_page.dart';
import 'package:allflow/features/spaces/presentation/pages/space_member_management_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/speech/speech_service.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _frameTimingFlushWindow = Duration(seconds: 2);
const _frameStep = Duration(microseconds: 8333);
const _appMotionWindow = Duration(milliseconds: 420);
const _routeMotionWindow = AppMotion.normal;
const _scrollWindow = Duration(milliseconds: 700);
const _keyboardWindow = Duration(milliseconds: 500);
const _startupPollWindow = Duration(milliseconds: 100);
const _ninetyFpsBudgetMicros = 11111;
const _scrollVelocity = 1500.0;
const _scrollStartHeightFraction = 0.65;
const _scrollDistanceHeightFraction = 0.35;
const _startupAttempts = 30;
const _taskCount = 120;
const _spaceCount = 80;
const _sharedTaskCount = 80;
const _openPageKey = Key('performance-open-page');
const _permissionOnly = bool.fromEnvironment('ALLFLOW_PERMISSION_PERF_ONLY');

late SharedPreferences _preferences;
late AppDatabase _database;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    WidgetController.hitTestWarningShouldBeFatal = true;
    SharedPreferences.setMockInitialValues({});
    _preferences = await SharedPreferences.getInstance();
    _database = _FakeAppDatabase();
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  });

  tearDownAll(() async {
    WidgetController.hitTestWarningShouldBeFatal = false;
    await _database.close();
  });

  testWidgets('profiles all main navigation surfaces', (tester) async {
    await tester.pumpWidget(_buildPerformanceApp());
    await _waitFor(
      tester,
      find.byKey(const Key('bottom-tab-today')),
    );

    await _measureFrames(
      binding,
      'inbox_scroll',
      () => _flingCurrentPage(tester),
    );

    await _measureFrames(
      binding,
      'calendar_open_scroll',
      () => _openTabAndScroll(
        tester,
        const Key('bottom-tab-calendar'),
      ),
    );

    await _measureFrames(
      binding,
      'spaces_open_scroll',
      () => _openTabAndScroll(
        tester,
        const Key('bottom-tab-spaces'),
      ),
    );

    await _measureFrames(
      binding,
      'profile_open_scroll',
      () => _openTabAndScroll(
        tester,
        const Key('bottom-tab-profile'),
      ),
    );

    await _measureFrames(
      binding,
      'capture_panel_open_close',
      () async {
        await tester.tap(find.byKey(const Key('bottom-tab-capture')));
        await _pumpWindow(tester, _appMotionWindow);
        await tester.tapAt(const Offset(32, 240));
        await _pumpWindow(tester, _appMotionWindow);
      },
    );

    await tester.tap(find.byKey(const Key('bottom-tab-today')));
    await _pumpWindow(tester, _appMotionWindow);

    await _measureFrames(
      binding,
      'inbox_search_keyboard',
      () async {
        await tester.tap(find.byTooltip('搜索'));
        await _pumpWindow(tester, _keyboardWindow);
        await tester.tapAt(const Offset(32, 320));
        await _pumpWindow(tester, _keyboardWindow);
      },
    );
  }, skip: _permissionOnly);

  testWidgets('profiles all secondary production pages', (tester) async {
    final tasks = _buildTasks(_taskCount);
    final spaces = _buildSpaces(_spaceCount);
    final sharedTasks = _buildSharedTasks(_sharedTaskCount);

    if (!_permissionOnly) {
      await _measurePage(
        binding,
        tester,
        reportKey: 'settings_page',
        page: const SettingsPage(),
        scroll: true,
      );
      await _measurePage(
        binding,
        tester,
        reportKey: 'edit_task_page',
        page: EditTaskPage(task: tasks.first),
        scroll: true,
        focusInput: true,
      );
      await _measurePage(
        binding,
        tester,
        reportKey: 'review_drafts_page',
        page: const ReviewDraftsPage(),
        scroll: true,
      );
      await _measurePage(
        binding,
        tester,
        reportKey: 'shared_pool_page',
        page: const SharedPoolPage(),
        scroll: true,
      );
      await _measurePage(
        binding,
        tester,
        reportKey: 'space_detail_page',
        page: SpaceDetailPage(space: spaces.first),
        scroll: true,
      );
      await _measurePage(
        binding,
        tester,
        reportKey: 'space_member_management_page',
        page: SpaceMemberManagementPage(space: spaces.first),
        scroll: true,
      );
      await _measurePage(
        binding,
        tester,
        reportKey: 'shared_task_edit_page',
        page: SharedTaskEditPage(
          space: spaces.first,
          initialSharedTask: sharedTasks.first,
        ),
        scroll: true,
        focusInput: true,
      );
      await _measurePage(
        binding,
        tester,
        reportKey: 'onboarding_page',
        page: const OnboardingPage(),
        scroll: true,
      );
      await _measurePage(
        binding,
        tester,
        reportKey: 'login_page',
        page: const LoginPage(),
        focusInput: true,
      );
      await _measurePage(
        binding,
        tester,
        reportKey: 'register_page',
        page: const RegisterPage(),
        scroll: true,
        focusInput: true,
      );
    }
    await _measurePage(
      binding,
      tester,
      reportKey: 'permission_guide_page',
      page: const PermissionGuidePage(),
    );
  });
}

Widget _buildPerformanceApp(
    {Widget home = const _PerformanceNavigationHost()}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_preferences),
      appDatabaseProvider.overrideWithValue(_database),
      todayTasksProvider.overrideWith(
        () => _FakeTodayTasksNotifier(_buildTasks(_taskCount)),
      ),
      spacesProvider.overrideWith(
        () => _FakeSpacesNotifier(_buildSpaces(_spaceCount)),
      ),
      sharedTasksProvider.overrideWith(
        () => _FakeSharedTasksNotifier(_buildSharedTasks(_sharedTaskCount)),
      ),
      ignoredSharedTasksProvider.overrideWith(
        (ref) => const Stream.empty(),
      ),
      pendingSpaceApplicationsProvider.overrideWith(
        (ref) => const Stream.empty(),
      ),
      spaceMembersProvider.overrideWith(
        (ref, spaceId) => const Stream.empty(),
      ),
      spaceJoinRequestsProvider.overrideWith(
        (ref, spaceId) => const Stream.empty(),
      ),
      spacePermissionProvider.overrideWith(
        (ref, spaceId) => const SpacePermission.owner(),
      ),
      sharedTaskCanPublishProvider.overrideWith(
        (ref, spaceId) => true,
      ),
    ],
    child: AppMotionScope(
      reduceMotion: false,
      child: MaterialApp(
        key: UniqueKey(),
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
    ),
  );
}

class _PerformanceNavigationHost extends StatefulWidget {
  const _PerformanceNavigationHost();

  @override
  State<_PerformanceNavigationHost> createState() =>
      _PerformanceNavigationHostState();
}

class _PerformanceNavigationHostState
    extends State<_PerformanceNavigationHost> {
  var _selectedIndex = 0;
  var _captureCreated = false;
  var _captureVisible = false;

  @override
  Widget build(BuildContext context) {
    return MainNavigationShell(
      selectedIndex: _selectedIndex,
      pages: const [
        InboxPage(),
        CalendarPage(),
        SpacesPage(),
        ProfilePage(),
      ],
      onTabSelected: (index) => setState(() => _selectedIndex = index),
      onCaptureTap: () {
        setState(() {
          _captureCreated = true;
          _captureVisible = true;
        });
      },
      onBackToHome: () => setState(() => _selectedIndex = 0),
      capturePanelVisible: _captureVisible,
      capturePanelDismissEnabled: true,
      onCaptureDismiss: () => setState(() => _captureVisible = false),
      capturePanel: _captureCreated
          ? CapturePanel(
              isActive: _captureVisible,
              onDestinationOpening: () =>
                  setState(() => _captureVisible = false),
              speech: const _AvailableSpeech(),
            )
          : null,
      syncStatus: const SyncRuntimeStatus.idle(),
      hasPendingSharedTasks: false,
    );
  }
}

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

class _FakeSharedTasksNotifier extends SharedTasksNotifier {
  _FakeSharedTasksNotifier(this._tasks);

  final List<SharedTask> _tasks;

  @override
  Future<List<SharedTask>> build() async => _tasks;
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

List<Task> _buildTasks(int count) {
  final base = DateTime(2026, 6, 23, 9);
  return List.generate(
    count,
    (index) => Task(
      id: 'perf-task-$index',
      userId: 'perf-user',
      title: '性能任务 $index',
      dueAt: base.add(Duration(minutes: index)),
      isImportant: index.isEven,
      note: '性能备注 $index',
      createdAt: base.subtract(Duration(days: index % 30)),
      updatedAt: base,
    ),
  );
}

List<Space> _buildSpaces(int count) {
  final base = DateTime(2026, 6, 23, 9);
  return List.generate(
    count,
    (index) => Space(
      id: 'perf-space-$index',
      name: '性能空间 $index',
      type: index.isEven ? 'class' : 'group',
      memberCount: index + 1,
      createdAt: base,
      updatedAt: base,
    ),
  );
}

List<SharedTask> _buildSharedTasks(int count) {
  final base = DateTime(2026, 6, 23, 9);
  return List.generate(
    count,
    (index) => SharedTask(
      id: 'perf-shared-task-$index',
      title: '共享性能任务 $index',
      spaceId: 'perf-space-${index % _spaceCount}',
      spaceName: '性能空间 ${index % _spaceCount}',
      dueAt: base.add(Duration(minutes: index)),
      createdBy: 'perf-user',
      postedBy: '性能用户',
      createdAt: base,
      updatedAt: base,
    ),
  );
}

class _PageLauncher extends StatelessWidget {
  const _PageLauncher({required this.page});

  final Widget page;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AppButton(
          key: _openPageKey,
          label: '打开',
          onPressed: () => Navigator.of(context).push(
            appSecondaryPageRoute(builder: (_) => page),
          ),
        ),
      ),
    );
  }
}

Future<void> _measureFrames(
  IntegrationTestWidgetsFlutterBinding binding,
  String reportKey,
  Future<void> Function() action,
) async {
  await Future<void>.delayed(_frameTimingFlushWindow);
  final frames = <FrameTiming>[];
  void collect(List<FrameTiming> timings) => frames.addAll(timings);

  binding.addTimingsCallback(collect);
  try {
    await action();
    await Future<void>.delayed(_frameTimingFlushWindow);
  } finally {
    binding.removeTimingsCallback(collect);
  }

  binding.reportData ??= <String, dynamic>{};
  final summary = _summarize(frames);
  binding.reportData![reportKey] = summary;
  expect(
    summary['accepted_90fps'],
    isTrue,
    reason: '$reportKey did not keep 90% of frames within 11.11ms',
  );
}

Future<void> _measurePage(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester, {
  required String reportKey,
  required Widget page,
  bool scroll = false,
  bool focusInput = false,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  await tester.pumpWidget(
    _buildPerformanceApp(home: _PageLauncher(page: page)),
  );
  await _pumpWindow(tester, _keyboardWindow);
  final openButton = find.byKey(_openPageKey).hitTestable();
  expect(openButton, findsOneWidget);

  await _measureFrames(binding, reportKey, () async {
    await tester.tap(openButton);
    await _pumpWindow(tester, _routeMotionWindow);
    expect(find.byWidget(page), findsOneWidget);
    if (scroll) {
      await _flingCurrentPage(tester);
    }
    if (focusInput) {
      final input = find.byType(TextField).hitTestable();
      expect(input, findsWidgets);
      await tester.tap(input.first);
      await _pumpWindow(tester, _keyboardWindow);
      await tester.tapAt(const Offset(32, 320));
      await _pumpWindow(tester, _keyboardWindow);
    }
  });
}

Map<String, Object> _summarize(List<FrameTiming> frames) {
  final build = frames
      .map((frame) => frame.buildDuration.inMicroseconds)
      .toList()
    ..sort();
  final raster = frames
      .map((frame) => frame.rasterDuration.inMicroseconds)
      .toList()
    ..sort();
  final overBudget = frames.where((frame) {
    return frame.buildDuration.inMicroseconds > _ninetyFpsBudgetMicros ||
        frame.rasterDuration.inMicroseconds > _ninetyFpsBudgetMicros;
  }).length;
  final withinBudgetPercent = frames.isEmpty
      ? 0.0
      : ((frames.length - overBudget) / frames.length) * 100;

  return <String, Object>{
    'frame_count': frames.length,
    'build_p50_ms': _percentileMillis(build, 50),
    'build_p90_ms': _percentileMillis(build, 90),
    'build_p95_ms': _percentileMillis(build, 95),
    'build_p99_ms': _percentileMillis(build, 99),
    'raster_p50_ms': _percentileMillis(raster, 50),
    'raster_p90_ms': _percentileMillis(raster, 90),
    'raster_p95_ms': _percentileMillis(raster, 95),
    'raster_p99_ms': _percentileMillis(raster, 99),
    'over_90fps_budget_count': overBudget,
    'within_90fps_budget_percent': withinBudgetPercent,
    'accepted_90fps': frames.isNotEmpty && withinBudgetPercent >= 90,
  };
}

double _percentileMillis(List<int> sortedMicros, int percentile) {
  if (sortedMicros.isEmpty) return 0;
  final index = ((sortedMicros.length - 1) * percentile / 100).round();
  return sortedMicros[index] / Duration.microsecondsPerMillisecond;
}

Future<void> _openTabAndScroll(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await _pumpWindow(tester, _appMotionWindow);
  await _flingCurrentPage(tester);
}

Future<void> _flingCurrentPage(WidgetTester tester) async {
  final logicalSize = tester.view.physicalSize / tester.view.devicePixelRatio;
  final start = Offset(
    logicalSize.width / 2,
    logicalSize.height * _scrollStartHeightFraction,
  );
  final offset = Offset(
    0,
    -(logicalSize.height * _scrollDistanceHeightFraction),
  );
  await tester.flingFrom(start, offset, _scrollVelocity);
  await _pumpWindow(tester, _scrollWindow);
}

Future<void> _pumpWindow(WidgetTester tester, Duration duration) async {
  final frameCount = duration.inMicroseconds ~/ _frameStep.inMicroseconds;
  for (var frame = 0; frame < frameCount; frame++) {
    await tester.pump(_frameStep);
  }
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < _startupAttempts; attempt++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(_startupPollWindow);
  }
  expect(finder, findsOneWidget);
}
