import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SpaceDetailTaskCard extends StatelessWidget {
  const SpaceDetailTaskCard({
    super.key,
    required this.task,
    required this.isDark,
    required this.onIgnore,
    required this.onAdd,
  });

  final SharedTask task;
  final bool isDark;
  final VoidCallback onIgnore;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final publisher = task.postedBy.trim().isEmpty ? '未知' : task.postedBy.trim();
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
              if (task.isImportant)
                Icon(
                  AppIcons.star,
                  color: isDark ? AppColors.darkWarning : AppColors.warning,
                  size: AppIconTokens.iconSizeSm,
                ),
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
