import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final GlobalKey<FormState> _profileSheetFormKey = GlobalKey<FormState>();
  final TextEditingController _displayNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _reminderInputController =
      TextEditingController();
  final TextEditingController _reminderFilterController =
      TextEditingController();

  bool _themeExpanded = false;
  bool _remindersExpanded = false;
  bool _profileExpanded = false;
  bool _remindersDescending = false;
  bool _isSaving = false;
  String _reminderFilter = '';

  @override
  void dispose() {
    _displayNameController.dispose();
    _emailController.dispose();
    _reminderInputController.dispose();
    _reminderFilterController.dispose();
    super.dispose();
  }

  Future<void> _runSaving(Future<void> Function() action) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await action();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _syncProfileControllers(SettingsState state) {
    final nameText = _displayNameController.text;
    final emailText = _emailController.text;
    if (nameText != state.displayName) {
      _displayNameController.value = TextEditingValue(
        text: state.displayName,
        selection:
            TextSelection.collapsed(offset: state.displayName.length),
      );
    }
    if (emailText != state.email) {
      _emailController.value = TextEditingValue(
        text: state.email,
        selection: TextSelection.collapsed(offset: state.email.length),
      );
    }
  }

  void _showMessage(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).maybePop(),
            child: Text(l10n.commonClose),
          ),
        ],
      );
      },
    );
  }

  String _initials(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'AR';
    return trimmed.length >= 2 ? trimmed.substring(0, 2) : trimmed;
  }

  Future<void> _pickSummaryTime() async {
    final current = ref.read(settingsProvider).dailySummaryTime;
    final picked =
        await showTimePicker(context: context, initialTime: current);
    if (picked == null) return;
    await _runSaving(() => ref
        .read(settingsProvider.notifier)
        .setDailySummaryTime(picked));
  }

  Future<void> _addReminder() async {
    final value = int.tryParse(_reminderInputController.text.trim());
    if (value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入有效的提醒分钟数')),
      );
      return;
    }
    final current = ref.read(settingsProvider).reminderLeadMinutes;
    final updated = <int>{...current, value}.toList()..sort();
    _reminderInputController.clear();
    await _runSaving(() => ref
        .read(settingsProvider.notifier)
        .setReminderLeadMinutes(updated));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final state = ref.watch(settingsProvider);
    _syncProfileControllers(state);

    final query = _reminderFilter.trim().toLowerCase();
    final reminders = state.reminderLeadMinutes.where((value) {
      final label = formatReminderLead(value).toLowerCase();
      return query.isEmpty ||
          label.contains(query) ||
          value.toString().contains(query);
    }).toList()
      ..sort((a, b) =>
          _remindersDescending ? b.compareTo(a) : a.compareTo(b));

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.surface,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageHorizontal),
              children: [
                const SizedBox(height: AppSpacing.pageTop),
                _buildTopBar(context),
                const SizedBox(height: AppSpacing.sectionGap),
                _buildProfileCard(isDark, state),
                const SizedBox(height: AppSpacing.sectionGap),
                _buildSectionLabel(isDark, l10n.settingsPreferences),
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _buildExpandableTile(
                        isDark,
                        icon: Icons.palette_outlined,
                        title: l10n.settingsAppTheme,
                        subtitle: state.themeLabel,
                        expanded: _themeExpanded,
                        onToggle: () => setState(
                            () => _themeExpanded = !_themeExpanded),
                        child: _buildThemeSelector(isDark, l10n, state),
                      ),
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.borderSubtle,
                      ),
                      _buildExpandableTile(
                        isDark,
                        icon: Icons.notifications_outlined,
                        title: l10n.settingsDefaultReminders,
                        subtitle: state.reminderSummary,
                        expanded: _remindersExpanded,
                        onToggle: () => setState(() =>
                            _remindersExpanded = !_remindersExpanded),
                        child: _buildRemindersSection(
                            isDark, l10n, state, reminders),
                      ),
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.borderSubtle,
                      ),
                      _buildSwitchRow(
                        isDark,
                        icon: Icons.summarize_outlined,
                        title: l10n.settingsDailySummary,
                        subtitle: state.dailySummaryTimeLabel,
                        value: state.dailySummaryEnabled,
                        onChanged: _isSaving
                            ? null
                            : (value) => _runSaving(() => ref
                                .read(settingsProvider.notifier)
                                .setDailySummaryEnabled(value)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),
                _buildSectionLabel(isDark, l10n.settingsAiPrivacy),
                const SizedBox(height: AppSpacing.sm),
                _buildAiPrivacyCard(isDark, l10n, state),
                const SizedBox(height: AppSpacing.sectionGap),
                _buildSectionLabel(isDark, l10n.settingsEditProfile),
                const SizedBox(height: AppSpacing.sm),
                _buildEditProfileCard(isDark, l10n, state),
                const SizedBox(height: AppSpacing.sectionGap),
                _buildInfoCard(
                  isDark,
                  icon: Icons.link_outlined,
                  title: '空间与协作联动',
                  subtitle:
                      '默认提醒、AI 隐私和资料修改会影响空间协作、任务捕获与账号展示。',
                ),
                const SizedBox(height: 40),
              ],
            ),
            if (_isSaving)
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

  Widget _buildTopBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return Row(
      children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new,
                size: 20,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            l10n.settingsTitle,
            style: AppTypography.navTitle.copyWith(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
        ),
          IconButton(
            icon: Icon(Icons.close,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
      ],
    );
  }

  Widget _buildProfileCard(bool isDark, SettingsState state) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor:
                isDark ? AppColors.darkPrimary : AppColors.primary,
            child: Text(
              _initials(state.displayName).toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.displayName,
                  style: AppTypography.titleLarge.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  state.email,
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _isSaving
                ? null
                : () => setState(() => _profileExpanded = !_profileExpanded),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceSecondary
                    : AppColors.surfaceSecondary,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.edit_outlined,
                  size: 18,
                  color: isDark
                      ? AppColors.darkPrimary
                      : AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(bool isDark, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: Text(
        title,
        style: AppTypography.captionBold.copyWith(
          color: isDark ? AppColors.darkPrimary : AppColors.primary,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildExpandableTile(
    bool isDark, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool expanded,
    required VoidCallback onToggle,
    required Widget child,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.cardPadding,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Icon(icon,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                    size: 22),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.bodyMedium.copyWith(
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppTypography.meta.copyWith(
                          color: isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(Icons.keyboard_arrow_down,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                      size: 20),
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.cardPadding, 0, AppSpacing.cardPadding, AppSpacing.md),
            child: child,
          ),
          crossFadeState:
              expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        ),
      ],
    );
  }

  Widget _buildSwitchRow(
    bool isDark, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(icon,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
              size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSelector(
      bool isDark, AppLocalizations l10n, SettingsState state) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final mode in ThemeMode.values)
          ChoiceChip(
            label: Text(
              switch (mode) {
                ThemeMode.system => l10n.settingsFollowSystem,
                ThemeMode.light => '浅色模式',
                ThemeMode.dark => '深色模式',
              },
            ),
            selected: state.themeMode == mode,
            selectedColor:
                isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
            labelStyle: TextStyle(
              color: state.themeMode == mode
                  ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                  : (isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary),
              fontWeight: state.themeMode == mode
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
            onSelected: _isSaving
                ? null
                : (_) => _runSaving(() => ref
                    .read(settingsProvider.notifier)
                    .setThemeMode(mode)),
          ),
      ],
    );
  }

  Widget _buildRemindersSection(bool isDark, AppLocalizations l10n,
      SettingsState state, List<int> reminders) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _reminderFilterController,
                onChanged: (value) =>
                    setState(() => _reminderFilter = value),
                decoration: InputDecoration(
                  labelText: '筛选提醒',
                  prefixIcon:
                      const Icon(Icons.search_outlined, size: 18),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              tooltip: _remindersDescending ? '升序' : '降序',
              onPressed: () => setState(
                  () => _remindersDescending = !_remindersDescending),
              icon: Icon(
                  _remindersDescending
                      ? Icons.south
                      : Icons.north,
                  size: 18),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (reminders.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceSecondary
                  : AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              '没有匹配项',
              style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.textTertiary),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: reminders
                .map(
                  (value) => Chip(
                    label: Text(formatReminderLead(value)),
                    onDeleted: _isSaving
                        ? null
                        : () async {
                            final updated =
                                List<int>.from(state.reminderLeadMinutes)
                                  ..remove(value);
                            await _runSaving(() => ref
                                .read(settingsProvider.notifier)
                                .setReminderLeadMinutes(updated));
                          },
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
                controller: _reminderInputController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '新增提醒(分钟)',
                  hintText: '例如 30',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: 12, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            ElevatedButton(
              onPressed: _isSaving ? null : _addReminder,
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
                onPressed: _isSaving ? null : _pickSummaryTime,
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
                onPressed: _isSaving
                    ? null
                    : () => _runSaving(() => ref
                        .read(settingsProvider.notifier)
                        .resetReminders()),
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

  Widget _buildAiPrivacyCard(
      bool isDark, AppLocalizations l10n, SettingsState state) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildSwitchRow(
            isDark,
            icon: Icons.save_outlined,
            title: l10n.settingsSaveSourceText,
            subtitle: l10n.settingsSaveSourceTextHint,
            value: state.saveSourceText,
            onChanged: _isSaving
                ? null
                : (value) => _runSaving(() => ref
                    .read(settingsProvider.notifier)
                    .setSaveSourceText(value)),
          ),
          Divider(
            height: 1,
            indent: 56,
            color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
          ),
          InkWell(
            onTap: () => _showMessage(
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
                  Icon(Icons.psychology_outlined,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                      size: 22),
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
                  Icon(Icons.chevron_right,
                      size: 20,
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(
                AppSpacing.cardPadding, 0, AppSpacing.cardPadding, AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkPrimaryLight
                  : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome,
                    size: 16,
                    color: isDark
                        ? AppColors.darkPrimary
                        : AppColors.primary),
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

  Widget _buildEditProfileCard(
      bool isDark, AppLocalizations l10n, SettingsState state) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(
                () => _profileExpanded = !_profileExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.cardPadding,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Icon(Icons.person_outline,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                      size: 22),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsEditProfile,
                          style: AppTypography.bodyMedium.copyWith(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.displayName,
                          style: AppTypography.meta.copyWith(
                            color: isDark
                                ? AppColors.darkTextTertiary
                                : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _profileExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                        size: 20),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.cardPadding, 0, AppSpacing.cardPadding, AppSpacing.md),
              child: Form(
                key: _profileSheetFormKey,
                child: Column(
                  children: [
                    _buildStyledTextField(
                      isDark,
                      controller: _displayNameController,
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
                      isDark,
                      controller: _emailController,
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
                            onPressed: _isSaving
                                ? null
                                : () => _runSaving(() => ref
                                    .read(settingsProvider.notifier)
                                    .resetProfile()),
                            child: Text(l10n.commonShow),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isSaving
                                ? null
                                : () async {
                                    if (!(_profileSheetFormKey
                                            .currentState
                                            ?.validate() ??
                                        false)) {
                                      return;
                                    }
                                    await _runSaving(() => ref
                                        .read(settingsProvider.notifier)
                                        .setProfile(
                                          displayName:
                                              _displayNameController
                                                  .text
                                                  .trim(),
                                          email: _emailController
                                              .text
                                              .trim(),
                                        ));
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark
                                  ? AppColors.darkPrimary
                                  : AppColors.primary,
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
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            crossFadeState: _profileExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    bool isDark, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkPrimaryLight
                  : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon,
                size: 20,
                color: isDark ? AppColors.darkPrimary : AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTypography.cardTitle.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    )),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: AppTypography.meta.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStyledTextField(
    bool isDark, {
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceSecondary
            : AppColors.surfaceSecondary,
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
          color: isDark
              ? AppColors.darkTextPrimary
              : AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: AppTypography.captionBold.copyWith(
            color: isDark
                ? AppColors.darkTextTertiary
                : AppColors.textTertiary,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
