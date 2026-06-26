import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme_preset.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motor/motor.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final brightness = Theme.of(context).brightness;
    final auto = selectedMode == ThemeMode.system;
    final effectiveMode =
        selectedMode == ThemeMode.dark ? ThemeMode.dark : ThemeMode.light;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Center(
            child: AppIconButton(
              icon: AppIcons.wb_sunny,
              iconWidget: _ThemeModeMotionIcon(
                icon: effectiveMode == ThemeMode.dark
                    ? AppIcons.dark_mode
                    : AppIcons.wb_sunny,
              ),
              tooltip: effectiveMode == ThemeMode.dark
                  ? l10n.settingsThemeLight
                  : l10n.settingsThemeDark,
              variant: AppActionVariant.secondary,
              shape: AppIconButtonShape.roundedRect,
              size: AppActionSize.lg,
              onPressed: () => onModeSelected(
                effectiveMode == ThemeMode.dark
                    ? ThemeMode.light
                    : ThemeMode.dark,
              ),
            ),
          ),
        ),
        Divider(
          height: 1,
          indent: AppActionTokens.settingsDividerIndent,
          color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
        ),
        SettingsSwitchRow(
          isDark: isDark,
          icon: AppIcons.auto_awesome,
          title: 'Auto',
          value: auto,
          onChanged: (value) => onModeSelected(
            value ? ThemeMode.system : effectiveMode,
          ),
          dense: true,
        ),
        Divider(
          height: 1,
          indent: AppActionTokens.settingsDividerIndent,
          color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final preset in AppThemePreset.values)
                  AppChip(
                    label: preset.label,
                    selected: preset == selectedPreset,
                    onTap: () => onPresetSelected(preset),
                    leading: _ThemePresetSwatch(
                      color: preset.primaryFor(brightness),
                    ),
                    size: AppActionSize.sm,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemePresetSwatch extends StatelessWidget {
  const _ThemePresetSwatch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox.square(
      dimension: AppIconTokens.xs,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
          ),
        ),
      ),
    );
  }
}

class _ThemeModeMotionIcon extends StatefulWidget {
  const _ThemeModeMotionIcon({required this.icon});

  final IconData icon;

  @override
  State<_ThemeModeMotionIcon> createState() => _ThemeModeMotionIconState();
}

class _ThemeModeMotionIconState extends State<_ThemeModeMotionIcon> {
  static const double _iconTransitionScaleDelta = 0.08;
  static const double _iconTransitionTurns = 0.08;

  late IconData _currentIcon;
  IconData? _previousIcon;

  @override
  void initState() {
    super.initState();
    _currentIcon = widget.icon;
  }

  @override
  void didUpdateWidget(covariant _ThemeModeMotionIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.icon == widget.icon) return;
    _previousIcon = oldWidget.icon;
    _currentIcon = widget.icon;
  }

  @override
  Widget build(BuildContext context) {
    final previousIcon = _previousIcon;
    return SingleMotionBuilder(
      motion: AppMotion.subtleMotion(context, AppMotionPreset.effect),
      from: previousIcon == null
          ? AppMotion.visibleProgress
          : AppMotion.hiddenProgress,
      value: AppMotion.visibleProgress,
      builder: (context, progress, child) {
        final clamped = progress
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        if (previousIcon != null && clamped >= AppMotion.visibleProgress) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _previousIcon = null);
          });
        }

        return Stack(
          alignment: Alignment.center,
          children: [
            if (previousIcon != null)
              _ThemeIconFrame(
                icon: previousIcon,
                opacity: AppMotion.visibleProgress - clamped,
                scale:
                    AppMotion.restScale - (clamped * _iconTransitionScaleDelta),
                turns: -clamped * _iconTransitionTurns,
              ),
            _ThemeIconFrame(
              icon: _currentIcon,
              opacity: clamped,
              scale: AppMotion.restScale -
                  _iconTransitionScaleDelta +
                  (clamped * _iconTransitionScaleDelta),
              turns:
                  (AppMotion.visibleProgress - clamped) * _iconTransitionTurns,
            ),
          ],
        );
      },
    );
  }
}

class _ThemeIconFrame extends StatelessWidget {
  const _ThemeIconFrame({
    required this.icon,
    required this.opacity,
    required this.scale,
    required this.turns,
  });

  final IconData icon;
  final double opacity;
  final double scale;
  final double turns;

  @override
  Widget build(BuildContext context) {
    final color = IconTheme.of(context).color;
    final size = IconTheme.of(context).size;
    return Opacity(
      opacity: opacity.clamp(
        AppMotion.hiddenProgress,
        AppMotion.visibleProgress,
      ),
      child: Transform.scale(
        scale: scale,
        child: RotationTransition(
          turns: AlwaysStoppedAnimation<double>(turns),
          child: Icon(
            icon,
            color: color,
            size: size,
          ),
        ),
      ),
    );
  }
}
