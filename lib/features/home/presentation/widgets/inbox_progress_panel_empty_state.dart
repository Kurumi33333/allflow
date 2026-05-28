import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_panel_tokens.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
    final colorScheme = Theme.of(context).colorScheme;
    final iconBox = compact
        ? InboxProgressPanelTokens.compactEmptyIconBox
        : InboxProgressPanelTokens.regularEmptyIconBox;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: iconBox,
          height: iconBox,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: iconBox,
                  height: iconBox,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colorScheme.primaryContainer.withValues(alpha: 0.26),
                  ),
                  child: Center(
                    child: FaIcon(
                      FontAwesomeIcons.clipboardCheck,
                      size: compact
                          ? InboxProgressPanelTokens.compactEmptyIconSize
                          : InboxProgressPanelTokens.regularEmptyIconSize,
                      color: colorScheme.primary.withValues(
                        alpha: InboxProgressPanelTokens.countIconOpacity,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: compact
                    ? InboxProgressPanelTokens.compactEmptyBadgeRight
                    : InboxProgressPanelTokens.regularEmptyBadgeRight,
                bottom: compact
                    ? InboxProgressPanelTokens.compactEmptyBadgeBottom
                    : InboxProgressPanelTokens.regularEmptyBadgeBottom,
                child: Container(
                  width: compact
                      ? InboxProgressPanelTokens.compactEmptyBadgeSize
                      : InboxProgressPanelTokens.regularEmptyBadgeSize,
                  height: compact
                      ? InboxProgressPanelTokens.compactEmptyBadgeSize
                      : InboxProgressPanelTokens.regularEmptyBadgeSize,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.surfaceRaised,
                      width: InboxProgressPanelTokens.badgeBorderWidth,
                    ),
                  ),
                  child: Icon(
                    AppIcons.check_rounded,
                    size: compact
                        ? InboxProgressPanelTokens.compactEmptyBadgeSize / 2
                        : InboxProgressPanelTokens.regularEmptyBadgeSize / 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Gap(AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '今日待办',
                style: (textTheme.titleLarge ?? AppTypography.titleLarge)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
              const Gap(AppSpacing.xs),
              Text(
                '今日没有待办任务',
                style:
                    (textTheme.bodyMedium ?? AppTypography.bodyMedium).copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(AppSpacing.xs),
              Text(
                '可以休息一下，先复习加新的学习计划。',
                style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
