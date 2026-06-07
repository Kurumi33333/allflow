import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SettingsAiPrivacySection extends StatelessWidget {
  const SettingsAiPrivacySection({
    super.key,
    required this.isDark,
    required this.l10n,
    required this.state,
    required this.isSaving,
    required this.onSaveSourceTextChanged,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final SettingsState state;
  final bool isSaving;
  final ValueChanged<bool> onSaveSourceTextChanged;

  @override
  Widget build(BuildContext context) {
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;

    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.pageOptionCard,
      showShadow: false,
      backgroundColor: isDark ? AppColors.darkSurfaceRaised : AppColors.card,
      child: Column(
        children: [
          SettingsSwitchRow(
            isDark: isDark,
            icon: AppIcons.save_outlined,
            title: l10n.settingsSaveSourceText,
            value: state.saveSourceText,
            onChanged: isSaving ? null : onSaveSourceTextChanged,
          ),
          Divider(
            height: 1,
            indent: AppActionTokens.settingsDividerIndent,
            color: dividerColor,
          ),
          SettingsActionRow(
            isDark: isDark,
            icon: AppIcons.psychology_outlined,
            title: l10n.settingsAiParsingPrivacy,
            onTap: () => _openPrivacyDetail(context),
            trailing: SettingsChevron(isDark: isDark),
          ),
        ],
      ),
    );
  }

  void _openPrivacyDetail(BuildContext context) {
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (_) => SettingsDetailPage(
          isDark: isDark,
          title: l10n.settingsAiParsingPrivacy,
          child: AppCard(
            padding: EdgeInsets.zero,
            borderRadius: AppRadius.pageOptionCard,
            showShadow: false,
            backgroundColor:
                isDark ? AppColors.darkSurfaceRaised : AppColors.card,
            child: SettingsActionRow(
              isDark: isDark,
              icon: AppIcons.shield_outlined,
              title: l10n.settingsPrivacyProvider,
              trailingValue: 'DeepSeek',
              trailing: const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
