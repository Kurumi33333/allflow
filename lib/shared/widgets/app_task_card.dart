import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_card.dart';

class AppTaskCard extends StatelessWidget {
  const AppTaskCard({
    super.key,
    required this.title,
    this.timeLabel,
    this.isDone = false,
    this.isStarred = false,
    this.onTap,
    this.onToggleDone,
    this.onToggleStar,
    this.margin,
    this.leading,
    this.trailing,
    this.subtitle,
    this.isCompleted = false,
  });

  final String title;
  final String? timeLabel;
  final bool isDone;
  final bool isStarred;
  final VoidCallback? onTap;
  final VoidCallback? onToggleDone;
  final VoidCallback? onToggleStar;
  final EdgeInsetsGeometry? margin;
  final Widget? leading;
  final Widget? trailing;
  final String? subtitle;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final done = isDone || isCompleted;
    final titleColor = done
        ? (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)
        : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);
    final metaColor = done
        ? (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)
        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);
    final starColor = isStarred
        ? (isDark ? AppColors.darkWarning : AppColors.warning)
        : (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary);

    final card = AppCard(
      margin: margin,
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      borderRadius: AppRadius.xxl,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _DoneButton(
            done: done,
            onTap: onToggleDone,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.cardTitle.copyWith(
                    color: titleColor,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (timeLabel != null || subtitle != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    timeLabel ?? subtitle!,
                    style: AppTypography.meta.copyWith(color: metaColor),
                  ),
                ],
                if (leading != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  leading!,
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isStarred)
            Icon(
              Icons.star,
              color: starColor,
              size: 22,
            )
          else
            Icon(
              Icons.star_border,
              color: starColor,
              size: 22,
            ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            trailing!,
          ],
        ],
      ),
    );

    if (onTap == null) {
      return card;
    }

    return GestureDetector(
      onTap: onTap,
      child: card,
    );
  }
}

class _DoneButton extends StatelessWidget {
  const _DoneButton({required this.done, this.onTap});

  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = done ? (isDark ? AppColors.darkSuccess : AppColors.success) : (isDark ? AppColors.darkBorder : AppColors.border);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: done ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: color, width: 2),
        ),
        child: done
            ? const Icon(Icons.check, size: 16, color: Colors.white)
            : null,
      ),
    );
  }
}
