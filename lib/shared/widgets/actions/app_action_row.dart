import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

class AppActionRow extends StatelessWidget {
  const AppActionRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailingValue,
    required this.trailing,
    this.onTap,
    this.dense = false,
    this.danger = false,
    this.fixedHeight,
    this.borderRadius,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final String? trailingValue;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool dense;
  final bool danger;
  final double? fixedHeight;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = danger
        ? (isDark ? AppColors.darkError : AppColors.error)
        : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);
    final subtitle = this.subtitle;
    final hasSubtitle = subtitle != null && subtitle.isNotEmpty;
    final trailingValue = this.trailingValue;
    final hasTrailingValue = trailingValue != null && trailingValue.isNotEmpty;
    final subtitleColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;
    final fixedHeight = this.fixedHeight;
    final borderRadius = this.borderRadius;
    final verticalPadding = fixedHeight == null
        ? (dense ? AppSpacing.sm : AppSpacing.md)
        : AppSpacing.none;

    final row = AppPressableSurface(
      onPressed: onTap,
      borderRadius: borderRadius,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: verticalPadding,
      ),
      constraints:
          fixedHeight == null ? null : BoxConstraints(minHeight: fixedHeight),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle.copyWith(color: titleColor),
                ),
                if (hasSubtitle) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: AppTypography.meta.copyWith(color: subtitleColor),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasTrailingValue) ...[
                    Flexible(
                      child: Text(
                        trailingValue,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style:
                            AppTypography.meta.copyWith(color: subtitleColor),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  trailing,
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (fixedHeight == null) {
      return row;
    }

    return SizedBox(width: double.infinity, height: fixedHeight, child: row);
  }
}
