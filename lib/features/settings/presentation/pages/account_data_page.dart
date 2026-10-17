import 'package:allflow/shared/widgets/app_dialog.dart';
import 'dart:convert';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/data/account_data_repository.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_section_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

class AccountDataPage extends ConsumerStatefulWidget {
  const AccountDataPage({super.key});

  @override
  ConsumerState<AccountDataPage> createState() => _AccountDataPageState();
}

class _AccountDataPageState extends ConsumerState<AccountDataPage> {
  bool _isExporting = false;
  bool _isDeleting = false;

  Future<void> _exportData() async {
    if (_isExporting || _isDeleting) return;
    setState(() => _isExporting = true);
    try {
      final json = await ref.read(accountDataRepositoryProvider).exportJson();
      if (!mounted) return;
      final size = MediaQuery.sizeOf(context);
      final date = DateTime.now();
      final dateStamp = '${date.year}${date.month.toString().padLeft(2, '0')}'
          '${date.day.toString().padLeft(2, '0')}';
      await SharePlus.instance.share(
        ShareParams(
          title: context.l10n.accountDataExportTitle,
          subject: context.l10n.accountDataExportTitle,
          text: context.l10n.accountDataExportShareText,
          files: [
            XFile.fromData(
              utf8.encode(json),
              mimeType: 'application/json',
            ),
          ],
          fileNameOverrides: ['allflow-account-data-$dateStamp.json'],
          sharePositionOrigin: Rect.fromLTWH(0, 0, size.width, size.height),
        ),
      );
    } on UnsyncedAccountDataException {
      if (mounted) {
        showAppFeedbackSnackBar(
          context,
          context.l10n.accountDataExportSyncRequired,
        );
      }
    } catch (_) {
      if (mounted) {
        showAppFeedbackSnackBar(
          context,
          context.l10n.accountDataExportFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<bool> _confirmDeletion() async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: AppShapes.smoothRect(AppRadius.dialog),
          title: Text(l10n.accountDataDeleteConfirmTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.accountDataDeleteConfirmBody),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: controller,
                onChanged: (_) => setDialogState(() {}),
                decoration: InputDecoration(
                  hintText: l10n.accountDataDeleteConfirmPhrase,
                  border: AppShapes.smoothInputBorder(
                    AppRadius.input,
                    side: BorderSide(
                      color: AppColors.of(dialogContext).border,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            AppButton(
              label: l10n.commonCancel,
              variant: AppActionVariant.tertiary,
              size: AppActionSize.sm,
              expand: false,
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            AppButton(
              label: l10n.accountDataDeleteButton,
              variant: AppActionVariant.danger,
              size: AppActionSize.sm,
              expand: false,
              onPressed:
                  controller.text.trim() == l10n.accountDataDeleteConfirmPhrase
                      ? () => Navigator.of(dialogContext).pop(true)
                      : null,
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    return confirmed ?? false;
  }

  Future<void> _deleteAccount() async {
    if (_isExporting || _isDeleting) return;
    if (!await _confirmDeletion() || !mounted) return;
    setState(() => _isDeleting = true);
    try {
      await ref.read(accountDataRepositoryProvider).deleteAccount();
      if (mounted) context.go(AppRoutes.login);
    } on LocalAccountCleanupException {
      if (!mounted) return;
      showAppFeedbackSnackBar(
        context,
        context.l10n.accountDataDeleteLocalCleanupFailed,
      );
      context.go(AppRoutes.login);
    } catch (_) {
      if (mounted) {
        showAppFeedbackSnackBar(context, context.l10n.accountDataDeleteFailed);
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppColors.of(context);

    return SettingsDetailPage(
      title: l10n.accountDataTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSectionLabel(
            isDark: isDark,
            title: l10n.accountDataExportTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            borderRadius: AppRadius.pageOptionCard,
            showShadow: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.accountDataExportBody,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.accountDataExportButton,
                  leading: Icon(AppIcons.save_outlined),
                  loading: _isExporting,
                  onPressed: _isDeleting ? null : _exportData,
                  size: AppActionSize.md,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          SettingsSectionLabel(
            isDark: isDark,
            title: l10n.accountDataDeleteTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            borderRadius: AppRadius.pageOptionCard,
            showShadow: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.accountDataDeleteBody,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.accountDataDeleteButton,
                  leading: Icon(AppIcons.delete_outline),
                  variant: AppActionVariant.danger,
                  loading: _isDeleting,
                  onPressed: _isExporting ? null : _deleteAccount,
                  size: AppActionSize.md,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
