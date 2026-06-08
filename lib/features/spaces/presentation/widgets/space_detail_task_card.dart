import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';

class SpaceDetailTaskCard extends StatelessWidget {
  const SpaceDetailTaskCard({
    super.key,
    required this.task,
    required this.isDark,
    required this.onIgnore,
    required this.onAdd,
    this.onRestore,
    this.onEdit,
    this.onDelete,
    this.ignored = false,
    this.canManage = false,
  });

  final SharedTask task;
  final bool isDark;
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
    final publisher =
        task.postedBy.trim().isEmpty ? '未知' : task.postedBy.trim();
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: AppTypography.sectionTitle.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              if (task.isImportant) AppMetaBadge.important(),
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
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                AppIcons.calendar_today_outlined,
                size: AppIconTokens.xs,
                color: isDark ? AppColors.darkError : AppColors.error,
              ),
              const SizedBox(width: AppSpacing.xs2),
              Text(
                formatSharedDue(task.dueAt),
                style: AppTypography.meta.copyWith(
                  color: isDark ? AppColors.darkError : AppColors.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: isDark
                    ? AppColors.darkSurfaceMuted
                    : AppColors.surfaceMuted,
                child: Text(
                  publisher.substring(0, 1),
                  style: AppTypography.captionBold.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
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
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (ignored)
            AppButton(
              label: l10n.spacesRestoreTask,
              size: AppActionSize.sm,
              leading: Icon(AppIcons.restart_alt_outlined),
              onPressed: onRestore,
            )
          else
            Row(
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
            ),
        ],
      ),
    );
  }
}
