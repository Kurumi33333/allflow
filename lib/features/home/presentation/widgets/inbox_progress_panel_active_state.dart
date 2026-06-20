import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_panel_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_ring.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class InboxProgressPanelActiveState extends StatelessWidget {
  const InboxProgressPanelActiveState({
    super.key,
    required this.compact,
    required this.ringSize,
    required this.done,
    required this.total,
    required this.progress,
  });

  final bool compact;
  final double ringSize;
  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InboxProgressRing(
          done: done,
          total: total,
          progress: progress,
          size: ringSize,
        ),
        Gap(compact
            ? InboxProgressPanelTokens.compactHorizontalGap
            : InboxProgressPanelTokens.regularHorizontalGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '今日进度',
                style: (textTheme.titleMedium ?? AppTypography.titleMedium),
              ),
              Gap(
                compact
                    ? InboxProgressPanelTokens.compactSectionGap
                    : InboxProgressPanelTokens.regularSectionGap,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: InboxProgressCountBlock(
                      compact: compact,
                      icon: AppIcons.fact_check_rounded,
                      iconTint: colorScheme.primary,
                      iconBg: colorScheme.primaryContainer,
                      count: done,
                      label: '已完成',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: compact
                        ? InboxProgressPanelTokens.compactDividerHeight
                        : InboxProgressPanelTokens.regularDividerHeight,
                    margin: EdgeInsets.symmetric(
                      horizontal: compact
                          ? InboxProgressPanelTokens.compactDividerGap
                          : InboxProgressPanelTokens.regularDividerGap,
                    ),
                    color: colorScheme.outlineVariant.withValues(
                        alpha: InboxProgressPanelTokens.dividerOpacity),
                  ),
                  Expanded(
                    child: InboxProgressCountBlock(
                      compact: compact,
                      icon: AppIcons.fact_check_rounded,
                      iconTint: colorScheme.tertiary,
                      iconBg: colorScheme.tertiaryContainer,
                      count: total - done,
                      label: '待完成',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}


class InboxProgressCountBlock extends StatelessWidget {
  const InboxProgressCountBlock({
    super.key,
    required this.compact,
    required this.icon,
    required this.iconTint,
    required this.iconBg,
    required this.count,
    required this.label,
  });

  final bool compact;
  final IconData icon;
  final Color iconTint;
  final Color iconBg;
  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final iconSize = compact ? AppSpacing.md : AppSpacing.md3 + AppSpacing.sm;
    final iconCircle = compact
        ? InboxProgressPanelTokens.compactCountIconCircle
        : InboxProgressPanelTokens.regularCountIconCircle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: iconCircle,
              height: iconCircle,
              decoration: BoxDecoration(
                color: iconBg.withValues(
                  alpha: InboxProgressPanelTokens.countIconBackgroundOpacity,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: iconTint.withValues(
                  alpha: InboxProgressPanelTokens.countIconOpacity,
                ),
                size: iconSize,
              ),
            ),
            const Gap(AppSpacing.sm),
            Expanded(
              child: Text(
                '$count',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (textTheme.titleLarge ?? AppTypography.titleLarge).copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.0,
                ),
              ),
            ),
          ],
        ),
        const Gap(AppSpacing.xs),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
