import 'dart:async';

import 'package:flutter/material.dart';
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
  WidgetsFlutterBinding.ensureInitialized();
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
      DisplayRefreshRateService.setHighRefreshRateEnabled(
        ref.read(settingsProvider).highRefreshRate,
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
        unawaited(DisplayRefreshRateService.setHighRefreshRateEnabled(next));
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
}
