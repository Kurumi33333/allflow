import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/data/sync/sync_diagnostics.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/settings/presentation/providers/sync_diagnostics_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_diagnostics_widgets.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsSyncDiagnosticsPanel extends ConsumerStatefulWidget {
  const SettingsSyncDiagnosticsPanel({
    super.key,
    required this.onRetrySync,
    this.loadDiagnostics,
  });

  final Future<void> Function() onRetrySync;
  final Future<SyncDiagnostics> Function()? loadDiagnostics;

  @override
  ConsumerState<SettingsSyncDiagnosticsPanel> createState() =>
      _SettingsSyncDiagnosticsPanelState();
}

class _SettingsSyncDiagnosticsPanelState
    extends ConsumerState<SettingsSyncDiagnosticsPanel> {
  Future<SyncDiagnostics>? _injectedDiagnosticsFuture;
  bool _isRetrying = false;

  @override
  void initState() {
    super.initState();
    final loader = widget.loadDiagnostics;
    if (loader != null) _injectedDiagnosticsFuture = loader();
  }

  void _refreshDiagnostics() {
    if (!mounted) return;
    final loader = widget.loadDiagnostics;
    if (loader != null) {
      final future = loader();
      setState(() {
        _injectedDiagnosticsFuture = future;
      });
    } else {
      ref.invalidate(syncDiagnosticsProvider);
    }
  }

  Future<void> _retrySync() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);
    try {
      await widget.onRetrySync();
      if (!mounted) return;
      _refreshDiagnostics();
    } catch (error) {
      if (!mounted) return;
      showAppFeedbackSnackBar(context, error.toString());
    } finally {
      if (mounted) {
        setState(() => _isRetrying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final diagnosticsFuture = widget.loadDiagnostics == null
        ? ref.watch(syncDiagnosticsProvider.future)
        : _injectedDiagnosticsFuture!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: l10n.settingsSyncRetryNow,
          loading: _isRetrying,
          onPressed: _isRetrying ? null : _retrySync,
        ),
        const SizedBox(height: AppSpacing.md),
        FutureBuilder<SyncDiagnostics>(
          future: diagnosticsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SettingsDiagnosticsLoading();
            }
            final data = snapshot.data;
            if (snapshot.hasError || data == null) {
              return SettingsDiagnosticsError(
                message:
                    snapshot.error?.toString() ?? l10n.settingsSyncReadFailed,
                onRefresh: _refreshDiagnostics,
              );
            }
            return _DiagnosticsSummary(
              diagnostics: data,
              onRefresh: _refreshDiagnostics,
            );
          },
        ),
      ],
    );
  }
}

class _DiagnosticsSummary extends StatelessWidget {
  const _DiagnosticsSummary({
    required this.diagnostics,
    required this.onRefresh,
  });

  final SyncDiagnostics diagnostics;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lastError = diagnostics.lastError;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;
    final rows = [
      SettingsDiagnosticsRow(
        label: l10n.settingsSyncCurrentStatus,
        value: _statusLabel(context, diagnostics),
        healthy: true,
        grouped: true,
      ),
      SettingsDiagnosticsRow(
        label: l10n.settingsSyncPendingUpload,
        value: l10n.settingsDiagnosticsItemCount(diagnostics.pendingCount),
        healthy: true,
        grouped: true,
      ),
      SettingsDiagnosticsRow(
        label: l10n.settingsSyncFailedQueue,
        value: l10n.settingsDiagnosticsItemCount(diagnostics.failedCount),
        healthy: diagnostics.failedCount == 0,
        grouped: true,
      ),
      SettingsDiagnosticsRow(
        label: l10n.settingsSyncRecentSuccess,
        value: _timeLabel(context, diagnostics.lastSuccessAt),
        healthy: true,
        grouped: true,
      ),
      SettingsDiagnosticsRow(
        label: l10n.settingsSyncRecentFailure,
        value: _timeLabel(context, diagnostics.lastFailureAt),
        healthy: diagnostics.lastFailureAt == null,
        grouped: true,
      ),
      SettingsDiagnosticsRow(
        label: l10n.settingsSyncRecentError,
        value: lastError == null || lastError.isEmpty
            ? l10n.settingsDiagnosticsNoValue
            : lastError,
        healthy: lastError == null || lastError.isEmpty,
        grouped: true,
        expandedValue: lastError != null && lastError.isNotEmpty,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < rows.length; index++) ...[
          rows[index],
          if (index < rows.length - 1) Divider(height: 1, color: dividerColor),
        ],
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                label: l10n.settingsDiagnosticsRefresh,
                variant: AppActionVariant.tertiary,
                size: AppActionSize.md,
                expand: false,
                backgroundColor: Colors.transparent,
                leading: Icon(AppIcons.restart_alt_outlined),
                onPressed: onRefresh,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _statusLabel(BuildContext context, SyncDiagnostics diagnostics) {
    final l10n = context.l10n;
    final status = diagnostics.runtimeStatus;
    final progress = status.progress;
    final suffix = progress == null ? '' : ' ${(progress * 100).round()}%';
    return switch (status.phase) {
      SyncPhase.idle => diagnostics.hasOutstanding
          ? l10n.settingsSyncWaiting
          : l10n.settingsSyncIdle,
      SyncPhase.pushing => '${l10n.settingsSyncUploading}$suffix',
      SyncPhase.pulling => '${l10n.settingsSyncPulling}$suffix',
    };
  }

  String _timeLabel(BuildContext context, DateTime? value) {
    if (value == null) return context.l10n.settingsDiagnosticsNoValue;
    return formatSettingsDiagnosticsTime(context, value);
  }
}
