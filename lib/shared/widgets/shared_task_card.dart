import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:flutter/material.dart';

class SharedTaskCard extends StatelessWidget {
  const SharedTaskCard({
    super.key,
    required this.task,
    required this.onIgnore,
    required this.onAdd,
    this.onRestore,
    this.onEdit,
    this.onDelete,
    this.ignored = false,
    this.canManage = false,
  });

  final SharedTask task;
  final VoidCallback onIgnore;
  final VoidCallback onAdd;
  final VoidCallback? onRestore;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool ignored;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    final publisher =
        task.postedBy.trim().isEmpty ? '未知' : task.postedBy.trim();
    final initial =
        task.postedBy.isNotEmpty ? task.postedBy.substring(0, 1).toUpperCase() : '?';

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(l10n, publisher, initial, colors),
          const SizedBox(height: AppSpacing.sm),
          _buildDueDateRow(colors),
          const SizedBox(height: AppSpacing.lg),
          _buildPublisherRow(l10n, publisher, initial, colors),
          const SizedBox(height: AppSpacing.md),
          _buildActionRow(l10n),
        ],
      ),
    );
  }

  Widget _buildHeader(
    AppLocalizations l10n,
    String publisher,
    String initial,
    AppColorsExtension colors,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: colors.primaryLight,
          child: Text(
            initial,
            style: AppTypography.captionBold.copyWith(
              color: colors.primary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.spacesPostedBy(publisher),
                style: AppTypography.meta.copyWith(
                  color: colors.textTertiary,
                ),
              ),
              const SizedBox(height: AppSpacing.micro),
              Text(
                task.title,
                style: AppTypography.sectionTitle.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (task.isImportant) ...[
          AppMetaBadge.important(),
          if (!ignored && canManage) ...[
            const SizedBox(width: AppSpacing.xs2),
            AppIconButton(
              icon: AppIcons.edit_outlined,
              tooltip: l10n.sharedTaskEditTitle,
              semanticLabel: l10n.sharedTaskEditTitle,
              variant: AppActionVariant.tertiary,
              size: AppActionSize.sm,
              shape: AppIconButtonShape.roundedRect,
              onPressed: onEdit,
            ),
            const SizedBox(width: AppSpacing.xs2),
            AppIconButton(
              icon: AppIcons.delete_outline,
              tooltip: l10n.sharedTaskDeleteTitle,
              semanticLabel: l10n.sharedTaskDeleteTitle,
              variant: AppActionVariant.danger,
              size: AppActionSize.sm,
              shape: AppIconButtonShape.roundedRect,
              onPressed: onDelete,
            ),
          ],
        ] else if (!ignored && canManage) ...[
          const SizedBox(width: AppSpacing.xs2),
          AppIconButton(
            icon: AppIcons.edit_outlined,
            tooltip: l10n.sharedTaskEditTitle,
            semanticLabel: l10n.sharedTaskEditTitle,
            variant: AppActionVariant.tertiary,
            size: AppActionSize.sm,
            shape: AppIconButtonShape.roundedRect,
            onPressed: onEdit,
          ),
          const SizedBox(width: AppSpacing.xs2),
          AppIconButton(
            icon: AppIcons.delete_outline,
            tooltip: l10n.sharedTaskDeleteTitle,
            semanticLabel: l10n.sharedTaskDeleteTitle,
            variant: AppActionVariant.danger,
            size: AppActionSize.sm,
            shape: AppIconButtonShape.roundedRect,
            onPressed: onDelete,
          ),
        ],
      ],
    );
  }

  Widget _buildDueDateRow(AppColorsExtension colors) {
    return Row(
      children: [
        Icon(
          AppIcons.calendar_today_outlined,
          size: AppIconTokens.xxs,
          color: colors.error,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          formatSharedDue(task.dueAt),
          style: AppTypography.meta.copyWith(
            color: colors.error,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildPublisherRow(
    AppLocalizations l10n,
    String publisher,
    String initial,
    AppColorsExtension colors,
  ) {
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: colors.surfaceMuted,
          child: Text(
            initial,
            style: AppTypography.captionBold.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            l10n.spacesPostedBy(publisher),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.meta.copyWith(
              color: colors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionRow(AppLocalizations l10n) {
    if (ignored) {
      return AppButton(
        label: l10n.spacesRestoreTask,
        size: AppActionSize.sm,
        leading: Icon(AppIcons.restart_alt_outlined),
        onPressed: onRestore,
      );
    }

    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: l10n.spacesIgnore,
            size: AppActionSize.sm,
            variant: AppActionVariant.tertiary,
            onPressed: onIgnore,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppButton(
            label: l10n.spacesAddToMyTodo,
            size: AppActionSize.sm,
            onPressed: onAdd,
          ),
        ),
      ],
    );
  }
}
