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

class MyApp extends ConsumerWidget {
  const MyApp({super.key, required this.routerConfig});

  final GoRouter routerConfig;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(syncBootstrapProvider);
    final themeMode =
        ref.watch(settingsProvider.select((value) => value.themeMode));
    final reduceMotion = ref.watch(
      settingsProvider.select((value) => value.reduceMotion),
    );
    return AppMotionScope(
      reduceMotion: reduceMotion,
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
        routerConfig: routerConfig,
      ),
    );
  }
}
