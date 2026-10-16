import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_page_content.dart';
import 'package:allflow/data/sync/sync_diagnostics.dart';
import 'package:allflow/services/notifications/notification_diagnostics.dart';
import 'package:allflow/services/notifications/notification_service.dart';
import 'package:allflow/shared/widgets/app_time_picker.dart';
import 'package:allflow/features/settings/presentation/pages/account_data_page.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({
    super.key,
    this.onSendDebugNotification,
    this.onRequestExactAlarmPermission,
    this.loadNotificationDiagnostics,
    this.onRetrySync,
    this.loadSyncDiagnostics,
  });

  final Future<NotificationTestResult> Function()? onSendDebugNotification;
  final Future<bool> Function()? onRequestExactAlarmPermission;
  final Future<NotificationDiagnostics> Function()? loadNotificationDiagnostics;
  final Future<void> Function()? onRetrySync;
  final Future<SyncDiagnostics> Function()? loadSyncDiagnostics;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final GlobalKey<FormState> _profileSheetFormKey = GlobalKey<FormState>();
  final TextEditingController _displayNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _displayNameController.dispose();
    _emailController.dispose();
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

  Future<void> _runPreferenceWrite(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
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

  void _popPage() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  Future<void> _pickSummaryTime() async {
    final current = ref.read(settingsProvider).dailySummaryTime;
    final picked = await showAppTimePicker(
      context: context,
      initialTime: current,
    );
    if (picked == null) return;
    await _runSaving(
        () => ref.read(settingsProvider.notifier).setDailySummaryTime(picked));
  }

  Future<void> _addReminder(int value) async {
    final current = ref.read(settingsProvider).reminderLeadMinutes;
    final updated = <int>{...current, value}.toList()..sort();
    await _runSaving(() =>
        ref.read(settingsProvider.notifier).setReminderLeadMinutes(updated));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final state = ref.watch(settingsProvider);
    _syncProfileControllers(state);

    return SettingsPageContent(
      isDark: isDark,
      l10n: l10n,
      state: state,
      isSaving: _isSaving,
      profileSheetFormKey: _profileSheetFormKey,
      displayNameController: _displayNameController,
      emailController: _emailController,
      onBack: _popPage,
      onClose: _popPage,
      onThemeModeSelected: (mode) => _runSaving(
          () => ref.read(settingsProvider.notifier).setThemeMode(mode)),
      onThemePresetSelected: (preset) => _runPreferenceWrite(
          () => ref.read(settingsProvider.notifier).setThemePreset(preset)),
      onDailySummaryEnabledChanged: _isSaving
          ? null
          : (value) => _runPreferenceWrite(() => ref
              .read(settingsProvider.notifier)
              .setDailySummaryEnabled(value)),
      onReduceMotionChanged: _isSaving
          ? null
          : (value) => _runPreferenceWrite(
              () => ref.read(settingsProvider.notifier).setReduceMotion(value)),
      onHighRefreshRateChanged: _isSaving
          ? null
          : (value) => _runPreferenceWrite(() =>
              ref.read(settingsProvider.notifier).setHighRefreshRate(value)),
      onSaveSourceTextChanged: (value) => _runPreferenceWrite(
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
      onSendDebugNotification: widget.onSendDebugNotification ??
          NotificationService.instance.showDebugNotification,
      onRequestExactAlarmPermission: widget.onRequestExactAlarmPermission ??
          NotificationService.instance.requestExactAlarmsPermission,
      loadNotificationDiagnostics: widget.loadNotificationDiagnostics,
      onRetrySync:
          widget.onRetrySync ?? () => ref.read(syncSchedulerProvider).syncNow(),
      loadSyncDiagnostics: widget.loadSyncDiagnostics,
      onResetProfile: () =>
          _runSaving(() => ref.read(settingsProvider.notifier).resetProfile()),
      onSaveProfile: () async {
        if (!(_profileSheetFormKey.currentState?.validate() ?? false)) return;
        await _runSaving(() => ref.read(settingsProvider.notifier).setProfile(
              displayName: _displayNameController.text.trim(),
              email: _emailController.text.trim(),
            ));
      },
      onManageAccountData: () => Navigator.of(context).push(
        appSecondaryPageRoute(builder: (_) => const AccountDataPage()),
      ),
    );
  }
}
