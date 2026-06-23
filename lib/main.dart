import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:allflow/core/auth/auth_state_notifier.dart';
import 'package:allflow/core/config/supabase_config.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/core/router/app_router.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/services/display/display_refresh_rate_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

late final SharedPreferences sharedPrefs;

void main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  _RuntimeDiagnostics.install(binding);
  await initializeDateFormatting('zh_CN');
  sharedPrefs = await SharedPreferences.getInstance();
  await Supabase.initialize(
      url: SupabaseConfig.url, anonKey: SupabaseConfig.anonKey);
  final authNotifier = AuthStateNotifier();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      ],
      child: MyApp(routerConfig: createAppRouter(authNotifier)),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key, required this.routerConfig});

  final GoRouter routerConfig;

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  late bool _appliedReduceMotion;
  Timer? _reduceMotionTimer;

  @override
  void initState() {
    super.initState();
    _appliedReduceMotion = ref.read(settingsProvider).reduceMotion;
    unawaited(
      _applyHighRefreshRate(
        ref.read(settingsProvider).highRefreshRate,
        source: 'startup',
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(syncBootstrapProvider);
    });
  }

  @override
  void dispose() {
    _reduceMotionTimer?.cancel();
    super.dispose();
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
        unawaited(_applyHighRefreshRate(next, source: 'settings'));
      },
    );
    final themeMode =
        ref.watch(settingsProvider.select((value) => value.themeMode));
    return AppMotionScope(
      reduceMotion: _appliedReduceMotion,
      child: MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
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
    debugPrint('[allflow.perf] frame timing logger enabled');
  }

  static void logRefreshRate({
    required bool enabled,
    required bool applied,
    required String source,
    required DisplayRefreshRateSnapshot? snapshot,
  }) {
    if (kReleaseMode) return;
    if (snapshot == null) {
      debugPrint(
        '[allflow.display] source=$source highRefresh=$enabled '
        'applied=$applied snapshot=unavailable',
      );
      return;
    }
    debugPrint(
      '[allflow.display] source=$source highRefresh=$enabled applied=$applied '
      'current=${_formatRefreshRate(snapshot.currentRefreshRate)} '
      'preferred=${_formatRefreshRate(snapshot.preferredRefreshRate)} '
      'highest=${_formatRefreshRate(snapshot.highestRefreshRate)}',
    );
  }

  static void _logFrameTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      debugPrint(
        '[allflow.frame] build=${_formatDuration(timing.buildDuration)} '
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
