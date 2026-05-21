import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_info_card.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_page_header.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_profile_card.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_section_label.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';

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
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal,
              ),
              children: [
                const SizedBox(height: AppSpacing.pageTop),
                SettingsPageHeader(
                  isDark: isDark,
                  title: l10n.settingsTitle,
                  onBack: onBack,
                  onClose: onClose,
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
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SettingsExpandableTile(
                        isDark: isDark,
                        icon: Icons.palette_outlined,
                        title: l10n.settingsAppTheme,
                        subtitle: state.themeLabel,
                        expanded: themeExpanded,
                        onToggle: onToggleTheme,
                        child: SettingsThemeSelector(
                          isDark: isDark,
                          l10n: l10n,
                          selectedMode: state.themeMode,
                          onModeSelected: onThemeModeSelected,
                        ),
                      ),
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                      ),
                      SettingsExpandableTile(
                        isDark: isDark,
                        icon: Icons.notifications_outlined,
                        title: l10n.settingsDefaultReminders,
                        subtitle: state.reminderSummary,
                        expanded: remindersExpanded,
                        onToggle: onToggleReminders,
                        child: _buildRemindersSection(context),
                      ),
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                      ),
                      SettingsSwitchRow(
                        isDark: isDark,
                        icon: Icons.motion_photos_off_outlined,
                        title: '减少动态效果',
                        subtitle: '低端机、列表过长或用户偏好时降低动画',
                        value: state.reduceMotion,
                        onChanged: onReduceMotionChanged,
                      ),
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                      ),
                      SettingsSwitchRow(
                        isDark: isDark,
                        icon: Icons.summarize_outlined,
                        title: l10n.settingsDailySummary,
                        subtitle: state.dailySummaryTimeLabel,
                        value: state.dailySummaryEnabled,
                        onChanged: onDailySummaryEnabledChanged,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),
                SettingsSectionLabel(isDark: isDark, title: l10n.settingsAiPrivacy),
                const SizedBox(height: AppSpacing.sm),
                _buildAiPrivacyCard(context),
                const SizedBox(height: AppSpacing.sectionGap),
                SettingsSectionLabel(isDark: isDark, title: l10n.settingsEditProfile),
                const SizedBox(height: AppSpacing.sm),
                _buildEditProfileCard(context),
                const SizedBox(height: AppSpacing.sectionGap),
                SettingsInfoCard(
                  isDark: isDark,
                  title: '空间与协作联动',
                  subtitle: '默认提醒、AI 隐私和资料修改会影响空间协作、任务捕获与账号展示。',
                ),
                const SizedBox(height: 40),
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
      ),
    );
  }

  String _initials(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'AR';
    return trimmed.length >= 2 ? trimmed.substring(0, 2) : trimmed;
  }

  Widget _buildRemindersSection(BuildContext context) {
    final query = reminderFilterController.text.trim().toLowerCase();
    final filtered = reminders.where((value) {
      final label = formatReminderLead(value).toLowerCase();
      return query.isEmpty || label.contains(query) || value.toString().contains(query);
    }).toList()
      ..sort((a, b) => remindersDescending ? b.compareTo(a) : a.compareTo(b));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: reminderFilterController,
                onChanged: onReminderFilterChanged,
                decoration: const InputDecoration(
                  labelText: '筛选提醒',
                  prefixIcon: Icon(Icons.search_outlined, size: 18),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              tooltip: remindersDescending ? '升序' : '降序',
              onPressed: onToggleRemindersDescending,
              icon: Icon(remindersDescending ? Icons.south : Icons.north, size: 18),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              '没有匹配项',
              style: TextStyle(
                color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              ),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: filtered
                .map(
                  (value) => Chip(
                    label: Text(formatReminderLead(value)),
                    onDeleted: isSaving
                        ? null
                        : () => onRemoveReminder(value),
                    deleteIconColor: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                )
                .toList(),
          ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: reminderInputController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '新增提醒(分钟)',
                  hintText: '例如 30',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            ElevatedButton(
              onPressed: isSaving ? null : () => onAddReminder(),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text('添加'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isSaving ? null : () => onPickSummaryTime(),
                icon: const Icon(Icons.schedule_outlined, size: 18),
                label: Text('摘要时间 ${state.dailySummaryTimeLabel}'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isSaving ? null : () => onResetReminders(),
                icon: const Icon(Icons.restart_alt_outlined, size: 18),
                label: const Text('重置提醒'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAiPrivacyCard(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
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
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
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
                            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.settingsAiParsingPrivacyHint,
                          style: AppTypography.meta.copyWith(
                            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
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
              color: isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.sm),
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
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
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

  Widget _buildEditProfileCard(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            onTap: onToggleProfile,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.cardPadding,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    size: 22,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsEditProfile,
                          style: AppTypography.bodyMedium.copyWith(
                            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.displayName,
                          style: AppTypography.meta.copyWith(
                            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: profileExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.cardPadding,
                0,
                AppSpacing.cardPadding,
                AppSpacing.md,
              ),
              child: Form(
                key: profileSheetFormKey,
                child: Column(
                  children: [
                    _buildStyledTextField(
                      context,
                      controller: displayNameController,
                      label: l10n.registerNameLabel,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.registerNameRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildStyledTextField(
                      context,
                      controller: emailController,
                      label: l10n.registerEmailLabel,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) {
                          return l10n.registerEmailRequired;
                        }
                        if (!text.contains('@')) {
                          return l10n.registerEmailInvalid;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isSaving
                                ? null
                                : () => onResetProfile(),
                            child: Text(l10n.commonShow),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isSaving
                                ? null
                                : () => onSaveProfile(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark ? AppColors.darkPrimary : AppColors.primary,
                              foregroundColor: Colors.white,
                            ),
                            child: Text(l10n.commonSave),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '保存后会同步到当前账号资料与本地缓存',
                      style: AppTypography.caption.copyWith(
                        color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            crossFadeState: profileExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildStyledTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppRadius.input),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: AppTypography.bodyLarge.copyWith(
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: AppTypography.captionBold.copyWith(
            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
