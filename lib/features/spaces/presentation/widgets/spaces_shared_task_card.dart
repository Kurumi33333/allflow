import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SpacesSharedTaskCard extends StatelessWidget {
  const SpacesSharedTaskCard({
    super.key,
    required this.task,
    required this.isDark,
    required this.postedByLabel,
    required this.postedByInitial,
    required this.onIgnore,
    required this.onAdd,
  });

  final SharedTask task;
  final bool isDark;
  final String postedByLabel;
  final String postedByInitial;
  final VoidCallback onIgnore;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: isDark
                    ? AppColors.darkPrimaryLight
                    : AppColors.primaryLight,
                child: Text(
                  postedByInitial,
                  style: AppTypography.captionBold.copyWith(
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      postedByLabel,
                      style: AppTypography.meta.copyWith(
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.micro),
                    Text(
                      task.title,
                      style: AppTypography.sectionTitle.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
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
                size: AppIconTokens.xxs,
                color: isDark ? AppColors.darkError : AppColors.error,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                formatSharedDue(task.dueAt),
                style: AppTypography.meta.copyWith(
                  color: isDark ? AppColors.darkError : AppColors.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              AppIconButton(
                icon: AppIcons.close,
                tooltip: l10n.spacesIgnore,
                variant: AppActionVariant.neutral,
                size: AppActionSize.sm,
                shape: AppIconButtonShape.roundedRect,
                onPressed: onIgnore,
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
          if (task.pulledCount > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${task.pulledCount} 位同学已添加',
              style: AppTypography.caption.copyWith(
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
