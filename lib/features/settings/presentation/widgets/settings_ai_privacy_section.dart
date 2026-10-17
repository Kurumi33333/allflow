import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/core/constants/app_cache_tokens.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/services/ai/ai_parse_cache_repository.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsAiPrivacySection extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;

    return SettingsSectionCard(
      isDark: isDark,
      children: [
        SettingsSwitchRow(
          isDark: isDark,
          icon: AppIcons.save_outlined,
          badgeColor: SettingsIconBadge.teal,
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
          badgeColor: SettingsIconBadge.indigo,
          title: l10n.settingsAiParsingPrivacy,
          onTap: () => _openPrivacyDetail(context, ref),
          trailing: SettingsChevron(isDark: isDark),
        ),
      ],
    );
  }

  void _openPrivacyDetail(BuildContext context, WidgetRef ref) {
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (detailContext) {
          final bodyColor =
              isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
          final dividerColor =
              isDark ? AppColors.darkBorder : AppColors.borderSubtle;

          return SettingsDetailPage(
            title: l10n.settingsAiParsingPrivacy,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.settingsAiPrivacyDataHeading,
                  style: AppTypography.captionBold.copyWith(color: bodyColor),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.settingsAiPrivacyDataDescription,
                  style: AppTypography.bodyMedium.copyWith(color: bodyColor),
                ),
                const SizedBox(height: AppSpacing.md),
                SettingsSectionCard(
                  isDark: isDark,
                  children: [
                    SettingsActionRow(
                      isDark: isDark,
                      icon: AppIcons.shield_outlined,
                      badgeColor: SettingsIconBadge.indigo,
                      title: l10n.settingsPrivacyProvider,
                      trailingValue: 'DeepSeek',
                      trailing: const SizedBox.shrink(),
                    ),
                    Divider(
                      height: 1,
                      indent: AppActionTokens.settingsDividerIndent,
                      color: dividerColor,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.cardPadding,
                        vertical: AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.settingsAiParseCache,
                            style: AppTypography.bodyMedium.copyWith(
                              color: bodyColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.settingsAiParseCacheDescription(
                              AppCacheTokens.aiParseMaxEntries,
                            ),
                            style: AppTypography.bodyMedium.copyWith(
                              color: bodyColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppButton(
                        label: l10n.settingsClearAiParseCache,
                        variant: AppActionVariant.tertiary,
                        size: AppActionSize.md,
                        expand: false,
                        backgroundColor: Colors.transparent,
                        leading: Icon(AppIcons.delete_outline),
                        onPressed: () => _clearParseCache(detailContext, ref),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _clearParseCache(BuildContext context, WidgetRef ref) async {
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: l10n.settingsClearAiParseCacheConfirmTitle,
      message: l10n.settingsClearAiParseCacheConfirmMessage,
      confirmLabel: l10n.settingsClearAiParseCacheConfirmButton,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    await AiParseCacheRepository(ref.read(appDatabaseProvider)).clear();
    if (!context.mounted) return;
    showAppFeedbackSnackBar(context, l10n.settingsClearAiParseCacheDone);
  }
}
