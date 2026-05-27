import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';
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
                    const SizedBox(height: 2),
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
                  size: 20,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                AppIcons.calendar_today_outlined,
                size: 13,
                color: isDark ? AppColors.darkError : AppColors.error,
              ),
              const SizedBox(width: 4),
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
              AppPressMotion(
                enabled: true,
                child: GestureDetector(
                  onTap: onIgnore,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceSecondary
                          : AppColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(
                      AppIcons.close,
                      size: 18,
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppPressMotion(
                  enabled: true,
                  child: GestureDetector(
                    onTap: onAdd,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkPrimary : AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        l10n.spacesAddToMyTodo,
                        style: AppTypography.button.copyWith(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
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

