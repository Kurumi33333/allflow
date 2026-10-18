import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme_preset.dart';
import 'package:allflow/data/sync/sync_diagnostics.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_ai_privacy_section.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_diagnostics_section.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_edit_profile_section.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_preferences_section.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_section_label.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/services/notifications/notification_diagnostics.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SettingsPageContent extends StatelessWidget {
  const SettingsPageContent({
    super.key,
    required this.isDark,
    required this.l10n,
    required this.state,
    required this.isSaving,
    required this.profileSheetFormKey,
    required this.displayNameController,
    required this.emailController,
    required this.onBack,
    required this.onClose,
    required this.onThemeModeSelected,
    required this.onThemePresetSelected,
    required this.onDailySummaryEnabledChanged,
    required this.onReduceMotionChanged,
    required this.onHighRefreshRateChanged,
    required this.onSaveSourceTextChanged,
    required this.onPickSummaryTime,
    required this.onAddReminder,
    required this.onRemoveReminder,
    required this.onResetReminders,
    required this.onSendDebugNotification,
    required this.onRequestExactAlarmPermission,
    this.loadNotificationDiagnostics,
    required this.onRetrySync,
    this.loadSyncDiagnostics,
    required this.onResetProfile,
    required this.onSaveProfile,
    required this.onManageAccountData,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final SettingsState state;
  final bool isSaving;
  final GlobalKey<FormState> profileSheetFormKey;
  final TextEditingController displayNameController;
  final TextEditingController emailController;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final ValueChanged<ThemeMode> onThemeModeSelected;
  final ValueChanged<AppThemePreset> onThemePresetSelected;
  final ValueChanged<bool>? onDailySummaryEnabledChanged;
  final ValueChanged<bool>? onReduceMotionChanged;
  final ValueChanged<bool>? onHighRefreshRateChanged;
  final ValueChanged<bool> onSaveSourceTextChanged;
  final Future<void> Function() onPickSummaryTime;
  final Future<void> Function(int minutes) onAddReminder;
  final ValueChanged<int> onRemoveReminder;
  final Future<void> Function() onResetReminders;
  final Future<NotificationTestResult> Function() onSendDebugNotification;
  final Future<bool> Function() onRequestExactAlarmPermission;
  final Future<NotificationDiagnostics> Function()? loadNotificationDiagnostics;
  final Future<void> Function() onRetrySync;
  final Future<SyncDiagnostics> Function()? loadSyncDiagnostics;
  final Future<void> Function() onResetProfile;
  final Future<void> Function() onSaveProfile;
  final VoidCallback onManageAccountData;

  @override
  Widget build(BuildContext context) {
    return AppLargeTitlePageScaffold(
      title: l10n.settingsTitle,
      backgroundColor: AppColors.of(context).surface,
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: l10n.navBack,
        onPressed: onBack,
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.sm,
            AppSpacing.pageHorizontal,
            AppSpacing.xl2,
          ),
          sliver: SliverList.list(
            children: [
              SettingsSectionLabel(
                isDark: isDark,
                title: l10n.settingsPreferences,
              ),
              const SizedBox(height: AppSpacing.sm),
              SettingsPreferencesSection(
                isDark: isDark,
                l10n: l10n,
                state: state,
                isSaving: isSaving,
                onThemeModeSelected: onThemeModeSelected,
                onThemePresetSelected: onThemePresetSelected,
                onDailySummaryEnabledChanged: onDailySummaryEnabledChanged,
                onReduceMotionChanged: onReduceMotionChanged,
                onHighRefreshRateChanged: onHighRefreshRateChanged,
                onAddReminder: onAddReminder,
                onRemoveReminder: onRemoveReminder,
                onPickSummaryTime: onPickSummaryTime,
                onResetReminders: onResetReminders,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              SettingsSectionLabel(
                isDark: isDark,
                title: l10n.settingsDiagnosticsSupport,
              ),
              const SizedBox(height: AppSpacing.sm),
              SettingsDiagnosticsSection(
                isDark: isDark,
                onSendDebugNotification: onSendDebugNotification,
                onRequestExactAlarmPermission: onRequestExactAlarmPermission,
                loadNotificationDiagnostics: loadNotificationDiagnostics,
                onRetrySync: onRetrySync,
                loadSyncDiagnostics: loadSyncDiagnostics,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              SettingsSectionLabel(
                isDark: isDark,
                title: l10n.settingsAiPrivacy,
              ),
              const SizedBox(height: AppSpacing.sm),
              SettingsAiPrivacySection(
                isDark: isDark,
                l10n: l10n,
                state: state,
                isSaving: isSaving,
                onSaveSourceTextChanged: onSaveSourceTextChanged,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              SettingsSectionLabel(
                isDark: isDark,
                title: l10n.settingsAccount,
              ),
              const SizedBox(height: AppSpacing.sm),
              SettingsEditProfileSection(
                isDark: isDark,
                l10n: l10n,
                isSaving: isSaving,
                displayName: state.displayName,
                profileFormKey: profileSheetFormKey,
                displayNameController: displayNameController,
                emailController: emailController,
                onResetProfile: onResetProfile,
                onSaveProfile: onSaveProfile,
                onManageAccountData: onManageAccountData,
              ),
            ],
          ),
        ),
      ],
      overlays: [
        if (isSaving)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                color: Colors.black.withValues(alpha: 0.03),
                alignment: Alignment.center,
                child: const CupertinoActivityIndicator(),
              ),
            ),
          ),
      ],
    );
  }
}
