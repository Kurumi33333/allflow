import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:allflow/core/auth/auth_state_notifier.dart';
import 'package:allflow/core/config/supabase_config.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/core/router/app_router.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/dev/preview_mode.dart';
import 'package:allflow/features/capture/presentation/providers/shared_capture_queue_provider.dart';
import 'package:allflow/features/notifications/presentation/providers/notification_task_action_provider.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_refresh_coordinator.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/services/display/display_refresh_rate_service.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

late final SharedPreferences sharedPrefs;

void main() {
  if (kPreviewMode && kDebugMode) debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  final binding = WidgetsFlutterBinding.ensureInitialized();
  _RuntimeDiagnostics.install(binding);
  runApp(const _BootstrapApp());
}

class _BootstrapApp extends StatefulWidget {
  const _BootstrapApp();

  @override
  State<_BootstrapApp> createState() => _BootstrapAppState();
}

class _BootstrapAppState extends State<_BootstrapApp> {
  SharedPreferences? _prefs;
  AppDatabase? _previewDatabase;
  AuthStateNotifier? _authNotifier;
  GoRouter? _routerConfig;
  Object? _error;

  @override
  void initState() {
    super.initState();
    AppLog.fireAndReport(
      _initialize(),
      module: 'startup',
      operation: 'bootstrap failed',
    );
  }

  @override
  void dispose() {
    _routerConfig?.dispose();
    _authNotifier?.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    try {
      await initializeDateFormatting('zh_CN');
      final prefs = await SharedPreferences.getInstance();
      sharedPrefs = prefs;
      await Supabase.initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.anonKey,
      );
      final previewDatabase = kPreviewMode ? await openPreviewDatabase() : null;
      final authNotifier = AuthStateNotifier();
      final routerConfig = createAppRouter(
        authNotifier,
        observers: [TalkerRouteObserver(AppLog.talker)],
      );
      if (!mounted) {
        routerConfig.dispose();
        authNotifier.dispose();
        return;
      }
      setState(() {
        _prefs = prefs;
        _previewDatabase = previewDatabase;
        _authNotifier = authNotifier;
        _routerConfig = routerConfig;
      });
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'allflow startup',
        ),
      );
      if (!mounted) return;
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _prefs;
    final routerConfig = _routerConfig;
    if (_error != null) {
      return _StartupFailureApp(error: _error);
    }
    if (prefs == null || routerConfig == null) {
      return const _StartupSplashApp();
    }
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (_previewDatabase != null)
          appDatabaseProvider.overrideWithValue(_previewDatabase!),
      ],
      child: MyApp(routerConfig: routerConfig),
    );
  }
}

class _StartupSplashApp extends StatelessWidget {
  const _StartupSplashApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: _StartupSplashScreen(),
    );
  }
}

class _StartupFailureApp extends StatelessWidget {
  const _StartupFailureApp({this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: kPreviewMode
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SelectableText(
                    'ALLFLOW Web preview initialization failed:\n$error',
                    style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                  ),
                ),
              )
            : const SizedBox.expand(),
      ),
    );
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key, required this.routerConfig});

  final GoRouter routerConfig;

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  late bool _appliedReduceMotion;
  Timer? _reduceMotionTimer;
  StreamSubscription<List<SharedMediaFile>>? _sharedMediaSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _listenForSharedMedia();
    _appliedReduceMotion = ref.read(settingsProvider).reduceMotion;
    AppLog.fireAndReport(
      _applyHighRefreshRate(
        ref.read(settingsProvider).highRefreshRate,
        source: 'startup',
      ),
      module: 'display',
      operation: 'startup high refresh apply failed',
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!kPreviewMode) {
        AppLog.fireAndReport(
          ref.read(notificationTaskActionProvider).synchronizeLocalReminders(),
          module: 'notification',
          operation: 'initialize and recover local reminders failed',
        );
        ref.read(syncBootstrapProvider);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reduceMotionTimer?.cancel();
    _sharedMediaSubscription?.cancel();
    super.dispose();
  }

  void _listenForSharedMedia() {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }
    try {
      _sharedMediaSubscription =
          ReceiveSharingIntent.instance.getMediaStream().listen(
                _enqueueSharedMedia,
                onError: (Object error, StackTrace stackTrace) => AppLog.error(
                  'capture',
                  'shared media stream failed',
                  error,
                  stackTrace,
                ),
              );
      AppLog.fireAndReport(
        _loadInitialSharedMedia(),
        module: 'capture',
        operation: 'load initial shared media',
      );
    } on MissingPluginException {
      // The plugin is only registered on Android and iOS.
    } catch (error, stackTrace) {
      AppLog.error(
          'capture', 'shared media listener failed', error, stackTrace);
    }
  }

  Future<void> _loadInitialSharedMedia() async {
    try {
      final media = await ReceiveSharingIntent.instance.getInitialMedia();
      _enqueueSharedMedia(media);
      await ReceiveSharingIntent.instance.reset();
    } on MissingPluginException {
      // The plugin is only registered on Android and iOS.
    } catch (error, stackTrace) {
      AppLog.error('capture', 'initial shared media failed', error, stackTrace);
    }
  }

  void _enqueueSharedMedia(List<SharedMediaFile> media) {
    final payload = SharedCapturePayload.fromMedia(media);
    if (payload.isEmpty) return;
    ref.read(sharedCaptureQueueProvider.notifier).enqueue(payload);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    ref.read(taskRefreshCoordinatorProvider).refreshTasks();
    if (!kPreviewMode) {
      AppLog.fireAndReport(
        ref.read(notificationTaskActionProvider).synchronizeLocalReminders(),
        module: 'notification',
        operation: 'resume local reminder recovery failed',
      );
    }
  }

  void _scheduleReduceMotion(bool value) {
    _reduceMotionTimer?.cancel();
    if (value == _appliedReduceMotion) {
      return;
    }
    _reduceMotionTimer = Timer(AppMotion.fast, () {
      if (!mounted) return;
      setState(() => _appliedReduceMotion = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(
      settingsProvider.select((value) => value.reduceMotion),
      (previous, next) => _scheduleReduceMotion(next),
    );
    ref.listen<bool>(
      settingsProvider.select((value) => value.highRefreshRate),
      (previous, next) {
        AppLog.fireAndReport(
          _applyHighRefreshRate(next, source: 'settings'),
          module: 'display',
          operation: 'settings high refresh apply failed',
        );
      },
    );
    final themeMode =
        ref.watch(settingsProvider.select((value) => value.themeMode));
    final themePreset =
        ref.watch(settingsProvider.select((value) => value.themePreset));
    return AppMotionScope(
      reduceMotion: _appliedReduceMotion,
      child: MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightFor(themePreset),
        darkTheme: AppTheme.darkFor(themePreset),
        themeMode: themeMode,
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: widget.routerConfig,
        builder: (context, child) {
          final app = _StartupSplashOverlay(
            child: child ?? const SizedBox.shrink(),
          );
          return kPreviewMode ? PreviewDeviceFrame(child: app) : app;
        },
      ),
    );
  }

  Future<void> _applyHighRefreshRate(
    bool enabled, {
    required String source,
  }) async {
    final applied =
        await DisplayRefreshRateService.setHighRefreshRateEnabled(enabled);
    final snapshot = await DisplayRefreshRateService.getRefreshRateSnapshot();
    _RuntimeDiagnostics.logRefreshRate(
      enabled: enabled,
      applied: applied,
      source: source,
      snapshot: snapshot,
    );
  }
}

class _StartupSplashOverlay extends StatefulWidget {
  const _StartupSplashOverlay({required this.child});

  final Widget child;

  @override
  State<_StartupSplashOverlay> createState() => _StartupSplashOverlayState();
}

class _StartupSplashOverlayState extends State<_StartupSplashOverlay> {
  bool _visible = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _timer = Timer(AppMotion.normal + AppMotion.normal, () {
        if (!mounted) return;
        setState(() => _visible = false);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_visible)
          const IgnorePointer(
            child: _StartupSplashScreen(),
          ),
      ],
    );
  }
}

class _StartupSplashScreen extends StatelessWidget {
  const _StartupSplashScreen();

  static const double _logoWidth = 196;

  @override
  Widget build(BuildContext context) {
    return const AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.black,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.black,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: ColoredBox(
        color: Colors.black,
        child: Center(
          child: Image(
            image: AssetImage('assets/icon/app_icon.png'),
            width: _logoWidth,
            filterQuality: FilterQuality.high,
            isAntiAlias: true,
          ),
        ),
      ),
    );
  }
}

abstract final class _RuntimeDiagnostics {
  const _RuntimeDiagnostics._();

  static const int _durationFractionDigits = 2;
  static const int _refreshRateFractionDigits = 1;
  static const bool _frameTimingsEnabled = bool.fromEnvironment(
    'ALLFLOW_LOG_FRAME_TIMINGS',
  );

  static bool _frameLoggerInstalled = false;

  static void install(WidgetsBinding binding) {
    if (kReleaseMode || !_frameTimingsEnabled || _frameLoggerInstalled) return;
    _frameLoggerInstalled = true;
    binding.addTimingsCallback(_logFrameTimings);
    AppLog.info('perf', 'frame timing logger enabled');
  }

  static void logRefreshRate({
    required bool enabled,
    required bool applied,
    required String source,
    required DisplayRefreshRateSnapshot? snapshot,
  }) {
    if (kReleaseMode) return;
    if (snapshot == null) {
      AppLog.info(
        'display',
        'source=$source highRefresh=$enabled '
            'applied=$applied snapshot=unavailable',
      );
      return;
    }
    AppLog.info(
      'display',
      'source=$source highRefresh=$enabled applied=$applied '
          'current=${_formatRefreshRate(snapshot.currentRefreshRate)} '
          'preferred=${_formatRefreshRate(snapshot.preferredRefreshRate)} '
          'highest=${_formatRefreshRate(snapshot.highestRefreshRate)}',
    );
  }

  static void _logFrameTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      AppLog.info(
        'frame',
        'build=${_formatDuration(timing.buildDuration)} '
            'raster=${_formatDuration(timing.rasterDuration)} '
            'total=${_formatDuration(timing.totalSpan)}',
      );
    }
  }

  static String _formatDuration(Duration duration) {
    final milliseconds =
        duration.inMicroseconds / Duration.microsecondsPerMillisecond;
    return '${milliseconds.toStringAsFixed(_durationFractionDigits)}ms';
  }

  static String _formatRefreshRate(double value) {
    if (value <= 0) return 'system-default';
    return '${value.toStringAsFixed(_refreshRateFractionDigits)}Hz';
  }
}
