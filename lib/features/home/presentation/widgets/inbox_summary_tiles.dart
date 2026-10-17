import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

/// 收集箱顶部的统计方块（参考 iOS 提醒事项的智能列表）：逾期、今天、待完成。
class InboxSummaryTiles extends StatelessWidget {
  const InboxSummaryTiles({
    super.key,
    required this.overdueCount,
    required this.todayCount,
    required this.pendingCount,
    this.onOverdueReview,
  });

  static const overdueKey = ValueKey('inbox-summary-overdue');
  static const todayKey = ValueKey('inbox-summary-today');
  static const pendingKey = ValueKey('inbox-summary-pending');

  final int overdueCount;
  final int todayCount;
  final int pendingCount;

  /// 有逾期任务时点击逾期方块进入逾期整理。
  final VoidCallback? onOverdueReview;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            key: overdueKey,
            icon: AppIcons.warning_amber,
            tint: overdueCount > 0 ? colors.error : colors.textTertiary,
            count: overdueCount,
            label: '逾期',
            semanticLabel: overdueCount > 0
                ? '${context.l10n.inboxOverdueReviewTooltip}, $overdueCount 项逾期'
                : '0 项逾期',
            onPressed: overdueCount > 0 ? onOverdueReview : null,
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: _SummaryTile(
            key: todayKey,
            icon: AppIcons.calendar_today_outlined,
            tint: colors.primary,
            count: todayCount,
            label: '今天',
            semanticLabel: '今天 $todayCount 项',
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: _SummaryTile(
            key: pendingKey,
            icon: AppIcons.inbox_outlined,
            tint: colors.textSecondary,
            count: pendingCount,
            label: '待完成',
            semanticLabel: '$pendingCount 项待完成',
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    super.key,
    required this.icon,
    required this.tint,
    required this.count,
    required this.label,
    required this.semanticLabel,
    this.onPressed,
  });

  final IconData icon;
  final Color tint;
  final int count;
  final String label;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressableSurface(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      backgroundColor: colors.surfaceRaised,
      customBorder: AppShapes.smoothRect(InboxPageTokens.summaryTileRadius),
      padding: const EdgeInsets.all(InboxPageTokens.summaryTilePadding),
      alignment: Alignment.topLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: InboxPageTokens.summaryIconCircle,
                height: InboxPageTokens.summaryIconCircle,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: Icon(icon, size: AppSpacing.md, color: Colors.white),
              ),
              const Spacer(),
              Text(
                '$count',
                style: AppTypography.headlineMedium.copyWith(
                  fontSize: InboxPageTokens.summaryCountSize,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs2),
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
