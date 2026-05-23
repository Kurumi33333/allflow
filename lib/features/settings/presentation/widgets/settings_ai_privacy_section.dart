import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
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
      borderRadius: AppRadius.lg,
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
          InkWell(
            onTap: () => onShowMessage(
              l10n.settingsDialogPrivacyTitle,
              l10n.settingsDialogPrivacyMessage,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.cardPadding,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.psychology_outlined,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                    size: 22,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsAiParsingPrivacy,
                          style: AppTypography.bodyMedium.copyWith(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.settingsAiParsingPrivacyHint,
                          style: AppTypography.meta.copyWith(
                            color: isDark
                                ? AppColors.darkTextTertiary
                                : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(
              AppSpacing.cardPadding,
              0,
              AppSpacing.cardPadding,
              AppSpacing.md,
            ),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color:
                  isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 16,
                  color: isDark ? AppColors.darkPrimary : AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'AI 会在你授权的情况下分析捕获内容，用于提取任务标题、截止日期、课程与提醒。',
                    style: AppTypography.caption.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
