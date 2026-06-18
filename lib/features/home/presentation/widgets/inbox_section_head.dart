import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class InboxSectionHead extends StatelessWidget {
  const InboxSectionHead({
    super.key,
    required this.title,
    this.trailing,
    this.trailingIcon,
    this.trailingWidget,
    this.onTrailingTap,
    this.titleStyle,
  });

  final String title;
  final String? trailing;
  final IconData? trailingIcon;
  final Widget? trailingWidget;
  final VoidCallback? onTrailingTap;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: titleStyle ??
                (textTheme.titleLarge ?? AppTypography.sectionTitle).copyWith(
                  color: colorScheme.onSurface,
                ),
          ),
        ),
        if (trailingWidget != null)
          trailingWidget!
        else if (trailing != null)
          AppPressableSurface(
            onPressed: onTrailingTap,
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  trailing!,
                  style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  trailingIcon ?? AppIcons.chevron_right_rounded,
                  size: AppSpacing.md,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
