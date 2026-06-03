import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_page_content.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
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
    if (_displayNameController.text != state.displayName) {
      _displayNameController.value = TextEditingValue(
        text: state.displayName,
        selection: TextSelection.collapsed(offset: state.displayName.length),
      );
    }
    if (_emailController.text != state.email) {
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
          title: Text(title),
          content: Text(message),
          actions: [
            AppButton(
              onPressed: () => Navigator.of(dialogContext).maybePop(),
              label: l10n.commonClose,
              variant: AppActionVariant.tertiary,
              size: AppActionSize.sm,
              expand: false,
            ),
          ],
        );
      },
    );
  }

  void _popPage() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  Future<void> _pickSummaryTime() async {
    final current = ref.read(settingsProvider).dailySummaryTime;
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked == null) return;
    await _runSaving(
        () => ref.read(settingsProvider.notifier).setDailySummaryTime(picked));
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
    await _runSaving(() =>
        ref.read(settingsProvider.notifier).setReminderLeadMinutes(updated));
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
      ..sort((a, b) => _remindersDescending ? b.compareTo(a) : a.compareTo(b));

    return SettingsPageContent(
      isDark: isDark,
      l10n: l10n,
      state: state,
      isSaving: _isSaving,
      themeExpanded: _themeExpanded,
      remindersExpanded: _remindersExpanded,
      profileExpanded: _profileExpanded,
      remindersDescending: _remindersDescending,
      profileSheetFormKey: _profileSheetFormKey,
      displayNameController: _displayNameController,
      emailController: _emailController,
      reminderInputController: _reminderInputController,
      reminderFilterController: _reminderFilterController,
      reminders: reminders,
      onBack: _popPage,
      onClose: _popPage,
      onToggleTheme: () => setState(() => _themeExpanded = !_themeExpanded),
      onToggleReminders: () =>
          setState(() => _remindersExpanded = !_remindersExpanded),
      onToggleProfile: () =>
          setState(() => _profileExpanded = !_profileExpanded),
      onThemeModeSelected: (mode) => _runSaving(
          () => ref.read(settingsProvider.notifier).setThemeMode(mode)),
      onDailySummaryEnabledChanged: _isSaving
          ? null
          : (value) => _runSaving(() => ref
              .read(settingsProvider.notifier)
              .setDailySummaryEnabled(value)),
      onReduceMotionChanged: _isSaving
          ? null
          : (value) => _runSaving(
              () => ref.read(settingsProvider.notifier).setReduceMotion(value)),
      onSaveSourceTextChanged: (value) => _runSaving(
          () => ref.read(settingsProvider.notifier).setSaveSourceText(value)),
      onPickSummaryTime: _pickSummaryTime,
      onAddReminder: _addReminder,
      onRemoveReminder: (value) {
        final updated = List<int>.from(state.reminderLeadMinutes)
          ..remove(value);
        _runSaving(() => ref
            .read(settingsProvider.notifier)
            .setReminderLeadMinutes(updated));
      },
      onResetReminders: () => _runSaving(
          () => ref.read(settingsProvider.notifier).resetReminders()),
      onResetProfile: () =>
          _runSaving(() => ref.read(settingsProvider.notifier).resetProfile()),
      onSaveProfile: () async {
        if (!(_profileSheetFormKey.currentState?.validate() ?? false)) return;
        await _runSaving(() => ref.read(settingsProvider.notifier).setProfile(
              displayName: _displayNameController.text.trim(),
              email: _emailController.text.trim(),
            ));
      },
      onShowMessage: _showMessage,
      onReminderFilterChanged: (value) =>
          setState(() => _reminderFilter = value),
      onToggleRemindersDescending: () =>
          setState(() => _remindersDescending = !_remindersDescending),
    );
  }
}
