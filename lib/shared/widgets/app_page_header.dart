import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.centerTitle = false,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasSubtitle = subtitle != null;
    final titleWidget = Text(
      title,
      textAlign: centerTitle ? TextAlign.center : TextAlign.left,
      style: AppTypography.pageTitle.copyWith(
        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
      ),
    );

    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (onBack != null) ...[
          AppHeaderRoundIconAction(
            icon: AppIcons.arrow_back_ios_new,
            tooltip: '返回',
            onPressed: onBack,
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        if (centerTitle) ...[
          const Spacer(),
          titleWidget,
          const Spacer(),
        ] else
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                titleWidget,
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle!,
                    style: AppTypography.bodyMedium.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.md),
          trailing!,
        ],
      ],
    );

    if (!hasSubtitle) {
      return SizedBox(
        height: kToolbarHeight,
        child: content,
      );
    }
    return content;
  }
}
