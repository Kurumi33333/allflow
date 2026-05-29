import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_panel_tokens.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:gap/gap.dart';

class InboxProgressPanelEmptyState extends StatelessWidget {
  const InboxProgressPanelEmptyState({
    super.key,
    required this.compact,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final iconBox = compact
        ? InboxProgressPanelTokens.compactHintIconBox
        : InboxProgressPanelTokens.regularHintIconBox;
    final iconSize = compact
        ? InboxProgressPanelTokens.compactHintIconSize
        : InboxProgressPanelTokens.regularHintIconSize;
    final verticalPadding = compact
        ? InboxProgressPanelTokens.compactHintVerticalPadding
        : InboxProgressPanelTokens.regularHintVerticalPadding;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: iconBox,
            height: iconBox,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryLight,
            ),
            child: Icon(
              AppIcons.check_circle_outline,
              size: iconSize,
              color: AppColors.primary,
            ),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '今日没有待办任务',
                  style: (textTheme.bodyMedium ?? AppTypography.bodyMedium)
                      .copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(AppSpacing.xs),
                Text(
                  '可以休息一下，稍后再回来看看。',
                  style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
