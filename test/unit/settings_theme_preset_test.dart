import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/core/theme/app_theme_preset.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('theme presets expose at least ten selectable colors', () {
    expect(AppThemePreset.values, hasLength(greaterThanOrEqualTo(10)));
    expect(AppThemePreset.values.map((preset) => preset.id), contains('pink'));
    expect(AppThemePreset.values.map((preset) => preset.id), contains('cyan'));
    expect(
      AppThemePreset.values.map((preset) => preset.id),
      contains('lavender'),
    );
  });

  test('AppTheme builds light and dark schemes from the selected preset', () {
    final light = AppTheme.lightFor(AppThemePreset.pink);
    final dark = AppTheme.darkFor(AppThemePreset.pink);

    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.colorScheme.primary, AppThemePreset.pink.lightPrimary);
    expect(dark.colorScheme.primary, AppThemePreset.pink.darkPrimary);
  });

  test('settings persist selected theme preset separately from brightness',
      () async {
    SharedPreferences.setMockInitialValues({
      'settings.theme_mode': 'dark',
      'settings.theme_preset': 'cyan',
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    addTearDown(container.dispose);

    final initial = container.read(settingsProvider);
    expect(initial.themeMode, ThemeMode.dark);
    expect(initial.themePreset, AppThemePreset.cyan);

    await container
        .read(settingsProvider.notifier)
        .setThemePreset(AppThemePreset.lavender);

    expect(
        container.read(settingsProvider).themePreset, AppThemePreset.lavender);
    expect(prefs.getString('settings.theme_preset'), 'lavender');
    expect(container.read(settingsProvider).themeMode, ThemeMode.dark);
  });
}
