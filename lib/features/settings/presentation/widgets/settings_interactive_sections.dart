import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';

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
    required this.isDark,
    required this.title,
    required this.child,
  });

  final bool isDark;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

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

class SettingsThemeSelector extends StatelessWidget {
  const SettingsThemeSelector({
    super.key,
    required this.isDark,
    required this.l10n,
    required this.selectedMode,
    required this.onModeSelected,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final ThemeMode selectedMode;
  final ValueChanged<ThemeMode> onModeSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final mode in ThemeMode.values)
          AppChip(
            label: switch (mode) {
              ThemeMode.system => l10n.settingsFollowSystem,
              ThemeMode.light => l10n.settingsThemeLight,
              ThemeMode.dark => l10n.settingsThemeDark,
            },
            selected: selectedMode == mode,
            onTap: () => onModeSelected(mode),
            size: AppActionSize.md,
          ),
      ],
    );
  }
}
