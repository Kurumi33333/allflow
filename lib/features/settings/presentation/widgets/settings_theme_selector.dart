import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme_preset.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/shared/widgets/actions/app_color_swatch_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsThemeSelector extends ConsumerWidget {
  const SettingsThemeSelector({
    super.key,
    required this.l10n,
    required this.onModeSelected,
    required this.onPresetSelected,
  });

  final AppLocalizations l10n;
  final ValueChanged<ThemeMode> onModeSelected;
  final ValueChanged<AppThemePreset> onPresetSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMode =
        ref.watch(settingsProvider.select((value) => value.themeMode));
    final selectedPreset =
        ref.watch(settingsProvider.select((value) => value.themePreset));
    final brightness = Theme.of(context).brightness;
    final auto = selectedMode == ThemeMode.system;
    final effectiveMode = auto
        ? (brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light)
        : selectedMode;
    final nextMode =
        effectiveMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Center(
            child: AppIconButton(
              icon: effectiveMode == ThemeMode.dark
                  ? AppIcons.dark_mode
                  : AppIcons.wb_sunny,
              tooltip: nextMode == ThemeMode.dark
                  ? l10n.settingsThemeDark
                  : l10n.settingsThemeLight,
              size: AppActionSize.lg,
              onPressed: () => onModeSelected(nextMode),
            ),
          ),
        ),
        AppActionRow(
          title: l10n.settingsFollowSystem,
          trailing: AppSwitch(
            value: auto,
            onChanged: (value) => onModeSelected(
              value ? ThemeMode.system : effectiveMode,
            ),
          ),
          onTap: () => onModeSelected(auto ? effectiveMode : ThemeMode.system),
          fixedHeight: AppActionTokens.settingsRowHeight,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.cardPadding,
            AppSpacing.sm,
            AppSpacing.cardPadding,
            AppSpacing.cardPadding,
          ),
          child: Align(
            alignment: Alignment.center,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                for (final preset in AppThemePreset.values)
                  AppColorSwatchButton(
                    tooltip: preset.label,
                    semanticLabel: preset.label,
                    color: preset.primaryFor(brightness),
                    selected: preset == selectedPreset,
                    onPressed: () => onPresetSelected(preset),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
