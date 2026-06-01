import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_ai_privacy_section.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_edit_profile_section.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_preferences_section.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_profile_card.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_section_label.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SettingsPageContent extends StatelessWidget {
  const SettingsPageContent({
    super.key,
    required this.isDark,
    required this.l10n,
    required this.state,
    required this.isSaving,
    required this.themeExpanded,
    required this.remindersExpanded,
    required this.profileExpanded,
    required this.remindersDescending,
    required this.profileSheetFormKey,
    required this.displayNameController,
    required this.emailController,
    required this.reminderInputController,
    required this.reminderFilterController,
    required this.reminders,
    required this.onBack,
    required this.onClose,
    required this.onToggleTheme,
    required this.onToggleReminders,
    required this.onToggleProfile,
    required this.onThemeModeSelected,
    required this.onDailySummaryEnabledChanged,
    required this.onReduceMotionChanged,
    required this.onSaveSourceTextChanged,
    required this.onPickSummaryTime,
    required this.onAddReminder,
    required this.onRemoveReminder,
    required this.onResetReminders,
    required this.onResetProfile,
    required this.onSaveProfile,
    required this.onShowMessage,
    required this.onReminderFilterChanged,
    required this.onToggleRemindersDescending,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final SettingsState state;
  final bool isSaving;
  final bool themeExpanded;
  final bool remindersExpanded;
  final bool profileExpanded;
  final bool remindersDescending;
  final GlobalKey<FormState> profileSheetFormKey;
  final TextEditingController displayNameController;
  final TextEditingController emailController;
  final TextEditingController reminderInputController;
  final TextEditingController reminderFilterController;
  final List<int> reminders;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleReminders;
  final VoidCallback onToggleProfile;
  final ValueChanged<ThemeMode> onThemeModeSelected;
  final ValueChanged<bool>? onDailySummaryEnabledChanged;
  final ValueChanged<bool>? onReduceMotionChanged;
  final ValueChanged<bool> onSaveSourceTextChanged;
  final Future<void> Function() onPickSummaryTime;
  final Future<void> Function() onAddReminder;
  final ValueChanged<int> onRemoveReminder;
  final Future<void> Function() onResetReminders;
  final Future<void> Function() onResetProfile;
  final Future<void> Function() onSaveProfile;
  final void Function(String title, String message) onShowMessage;
  final ValueChanged<String> onReminderFilterChanged;
  final VoidCallback onToggleRemindersDescending;

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      safeArea: false,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        titleSpacing: AppSpacing.pageHorizontal,
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
            ),
            children: [
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  AppHeaderRoundIconAction(
                    icon: AppIcons.arrow_back_ios_new,
                    tooltip: '返回',
                    onPressed: onBack,
                  ),
                  const Spacer(),
                  AppHeaderRoundIconAction(
                    icon: AppIcons.close,
                    tooltip: '关闭',
                    onPressed: onClose,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              SettingsProfileCard(
                isDark: isDark,
                state: state,
                initials: _initials(state.displayName),
                onEdit: onToggleProfile,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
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
                themeExpanded: themeExpanded,
                remindersExpanded: remindersExpanded,
                remindersDescending: remindersDescending,
                reminders: reminders,
                reminderInputController: reminderInputController,
                reminderFilterController: reminderFilterController,
                onToggleTheme: onToggleTheme,
                onToggleReminders: onToggleReminders,
                onThemeModeSelected: onThemeModeSelected,
                onDailySummaryEnabledChanged: onDailySummaryEnabledChanged,
                onReduceMotionChanged: onReduceMotionChanged,
                onReminderFilterChanged: onReminderFilterChanged,
                onToggleRemindersDescending: onToggleRemindersDescending,
                onAddReminder: onAddReminder,
                onRemoveReminder: onRemoveReminder,
                onPickSummaryTime: onPickSummaryTime,
                onResetReminders: onResetReminders,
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
                onShowMessage: onShowMessage,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              SettingsSectionLabel(
                isDark: isDark,
                title: l10n.settingsEditProfile,
              ),
              const SizedBox(height: AppSpacing.sm),
              SettingsEditProfileSection(
                isDark: isDark,
                l10n: l10n,
                isSaving: isSaving,
                profileExpanded: profileExpanded,
                displayName: state.displayName,
                profileFormKey: profileSheetFormKey,
                displayNameController: displayNameController,
                emailController: emailController,
                onToggleProfile: onToggleProfile,
                onResetProfile: onResetProfile,
                onSaveProfile: onSaveProfile,
              ),
              const SizedBox(height: AppSpacing.xl2),
            ],
          ),
          if (isSaving)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.03),
                  alignment: Alignment.topCenter,
                  child: const LinearProgressIndicator(minHeight: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _initials(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'AR';
    return trimmed.length >= 2 ? trimmed.substring(0, 2) : trimmed;
  }
}
