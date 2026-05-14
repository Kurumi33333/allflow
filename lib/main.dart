import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:allflow/core/auth/auth_state_notifier.dart';
import 'package:allflow/core/config/supabase_config.dart';
import 'package:allflow/core/router/app_router.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

late final SharedPreferences sharedPrefs;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sharedPrefs = await SharedPreferences.getInstance();
  await Supabase.initialize(url: SupabaseConfig.url, anonKey: SupabaseConfig.anonKey);
  final authNotifier = AuthStateNotifier();
  runApp(ProviderScope(child: MyApp(routerConfig: createAppRouter(authNotifier))));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key, required this.routerConfig});

  final GoRouter routerConfig;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'CampusTodo',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: routerConfig,
    );
  }
}
