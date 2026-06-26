import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/core/theme/app_theme_preset.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('theme preset selection updates rendered app theme',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: Consumer(
          builder: (context, ref, child) {
            final settings = ref.watch(settingsProvider);
            return MaterialApp(
              theme: AppTheme.lightFor(settings.themePreset),
              darkTheme: AppTheme.darkFor(settings.themePreset),
              themeMode: settings.themeMode,
              locale: const Locale('zh', 'CN'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: const SettingsPage(),
            );
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('应用主题'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('青色'));
    await tester.pump(const Duration(milliseconds: 500));

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(
      materialApp.theme?.colorScheme.primary,
      AppThemePreset.cyan.lightPrimary,
    );
    expect(prefs.getString('settings.theme_preset'), AppThemePreset.cyan.id);
  });
}
