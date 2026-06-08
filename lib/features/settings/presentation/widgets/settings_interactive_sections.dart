import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:motor/motor.dart';

class SettingsActionRow extends StatelessWidget {
  const SettingsActionRow({
    super.key,
    required this.isDark,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingValue,
    this.onTap,
    required this.trailing,
    this.dense = false,
  });

  final bool isDark;
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingValue;
  final VoidCallback? onTap;
  final Widget trailing;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return AppActionRow(
      leading: Icon(
        icon,
        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        size: AppIconTokens.iconSizeMd,
      ),
      title: title,
      subtitle: subtitle,
      trailingValue: trailingValue,
      trailing: trailing,
      onTap: onTap,
      dense: dense,
      fixedHeight: AppActionTokens.settingsRowHeight,
    );
  }
}

class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    super.key,
    required this.isDark,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.dense = false,
  });

  final bool isDark;
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return SettingsActionRow(
      isDark: isDark,
      icon: icon,
      title: title,
      subtitle: subtitle,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      trailing: Switch(value: value, onChanged: onChanged),
      dense: dense,
    );
  }
}

class SettingsChevron extends StatelessWidget {
  const SettingsChevron({
    super.key,
    required this.isDark,
  });

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final color = isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;

    return Icon(
      AppIcons.chevron_right,
      color: color,
      size: AppIconTokens.iconSizeSm,
    );
  }
}

class SettingsDetailPage extends StatelessWidget {
  const SettingsDetailPage({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppPageScaffold(
      safeArea: false,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      extendBodyBehindAppBar: true,
      appBar: AppGlassAppBar(title: title),
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: l10n?.navBack ?? 'Back',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppPageLayoutTokens.appBarHeaderActionContentInset(context),
          AppSpacing.pageHorizontal,
          AppSpacing.xl2,
        ),
        children: [child],
      ),
    );
  }
}

class SettingsThemeSelector extends ConsumerWidget {
  const SettingsThemeSelector({
    super.key,
    required this.l10n,
    required this.onModeSelected,
  });

  final AppLocalizations l10n;
  final ValueChanged<ThemeMode> onModeSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMode =
        ref.watch(settingsProvider.select((value) => value.themeMode));
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
              iconWidget: _ThemeModeAnimatedIcon(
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
      ],
    );
  }
}

class _ThemeModeAnimatedIcon extends StatefulWidget {
  const _ThemeModeAnimatedIcon({required this.icon});

  final IconData icon;

  @override
  State<_ThemeModeAnimatedIcon> createState() => _ThemeModeAnimatedIconState();
}

class _ThemeModeAnimatedIconState extends State<_ThemeModeAnimatedIcon> {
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
  void didUpdateWidget(covariant _ThemeModeAnimatedIcon oldWidget) {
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
