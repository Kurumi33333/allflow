import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Reusable row for inbox tasks (pending and completed).
/// Layout: [checkbox] [gap] [title] [gap] [time + chevron]
class InboxTaskRow extends StatelessWidget {
  const InboxTaskRow({
    super.key,
    required this.title,
    required this.timeLabel,
    required this.onTap,
    required this.onCheckboxTap,
    required this.checkbox,
    this.padding,
    this.titleStyle,
    this.timeStyle,
    this.timeColor,
    this.chevronColor,
  });

  final String title;
  final String timeLabel;
  final VoidCallback onTap;
  final VoidCallback onCheckboxTap;

  /// The checkbox widget (circle, checked circle, etc).
  final Widget checkbox;

  final EdgeInsetsGeometry? padding;

  final TextStyle? titleStyle;
  final TextStyle? timeStyle;
  final Color? timeColor;
  final Color? chevronColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: padding ??
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + AppSpacing.sm2,
            vertical: AppSpacing.sm2,
          ),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onCheckboxTap,
            child: checkbox,
          ),
          const SizedBox(width: AppSpacing.sm2),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleStyle ??
                    (textTheme.bodyMedium ?? AppTypography.bodyMedium).copyWith(
                      color: AppColors.textPrimary,
                    ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Row(
              children: [
                Text(
                  timeLabel,
                  style: timeStyle ??
                      (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                        color: timeColor ?? AppColors.textTertiary,
                        fontWeight: FontWeight.w400,
                      ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  AppIcons.chevron_right_rounded,
                  size: AppSpacing.md,
                  color: chevronColor ?? AppColors.iconTertiary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
