import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_info_card.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';

class SettingsAiPrivacySection extends StatelessWidget {
  const SettingsAiPrivacySection({
    super.key,
    required this.isDark,
    required this.l10n,
    required this.state,
    required this.isSaving,
    required this.onSaveSourceTextChanged,
    required this.onShowMessage,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final SettingsState state;
  final bool isSaving;
  final ValueChanged<bool> onSaveSourceTextChanged;
  final void Function(String title, String message) onShowMessage;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.xl,
      showShadow: false,
      backgroundColor: isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
      child: Column(
        children: [
          SettingsSwitchRow(
            isDark: isDark,
            icon: Icons.save_outlined,
            title: l10n.settingsSaveSourceText,
            subtitle: l10n.settingsSaveSourceTextHint,
            value: state.saveSourceText,
            onChanged: isSaving ? null : onSaveSourceTextChanged,
          ),
          Divider(
            height: 1,
            indent: 56,
            color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
          ),
          SettingsActionRow(
            isDark: isDark,
            icon: Icons.psychology_outlined,
            title: l10n.settingsAiParsingPrivacy,
            subtitle: l10n.settingsAiParsingPrivacyHint,
            onTap: () => onShowMessage(
              l10n.settingsDialogPrivacyTitle,
              l10n.settingsDialogPrivacyMessage,
            ),
            trailing: Icon(
              Icons.chevron_right,
              size: 20,
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.textTertiary,
            ),
          ),
          SettingsInfoCard(
            isDark: isDark,
            title: 'AI 授权说明',
            subtitle: 'AI 会在你授权的情况下分析捕获内容，用于提取任务标题、截止日期、课程与提醒。',
          ),
        ],
      ),
    );
  }
}
