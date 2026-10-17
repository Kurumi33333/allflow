import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/shared/widgets/app_stat_tile.dart';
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
    final tileColor = InboxPageTokens.secondaryFill(context);
    return Row(
      children: [
        Expanded(
          child: AppStatTile(
            backgroundColor: tileColor,
            compact: true,
            key: overdueKey,
            icon: AppIcons.warning_amber,
            tint: overdueCount > 0 ? colors.error : colors.textTertiary,
            value: '$overdueCount',
            label: '逾期',
            semanticLabel: overdueCount > 0
                ? '${context.l10n.inboxOverdueReviewTooltip}, $overdueCount 项逾期'
                : '0 项逾期',
            onPressed: overdueCount > 0 ? onOverdueReview : null,
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: AppStatTile(
            backgroundColor: tileColor,
            compact: true,
            key: todayKey,
            icon: AppIcons.calendar_today_outlined,
            tint: colors.primary,
            value: '$todayCount',
            label: '今天',
            semanticLabel: '今天 $todayCount 项',
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: AppStatTile(
            backgroundColor: tileColor,
            compact: true,
            key: pendingKey,
            icon: AppIcons.inbox_outlined,
            tint: colors.textTertiary,
            value: '$pendingCount',
            label: '待完成',
            semanticLabel: '$pendingCount 项待完成',
          ),
        ),
      ],
    );
  }
}
