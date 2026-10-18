import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_stat_tile.dart';
import 'package:flutter/material.dart';

/// 空间页顶部的共享任务统计方块：待我处理、待认领、我负责。
class SpacesSummaryTiles extends StatelessWidget {
  const SpacesSummaryTiles({
    super.key,
    required this.pendingCount,
    required this.unclaimedCount,
    required this.mineCount,
    required this.pendingSemanticLabel,
    required this.isLoading,
    required this.hasLoadError,
    required this.onOpenPending,
    required this.onOpenUnclaimed,
    required this.onOpenMine,
    required this.unclaimedLabel,
    required this.mineLabel,
  });

  static const pendingKey = ValueKey('spaces-summary-pending');

  final int pendingCount;
  final int unclaimedCount;
  final int mineCount;
  final String pendingSemanticLabel;
  final bool isLoading;
  final bool hasLoadError;
  final VoidCallback onOpenPending;
  final VoidCallback onOpenUnclaimed;
  final VoidCallback onOpenMine;
  final String unclaimedLabel;
  final String mineLabel;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final tileColor = AppColors.of(context).secondaryFill;
    return Row(
      children: [
        Expanded(
          child: AppStatTile(
            backgroundColor: tileColor,
            key: pendingKey,
            icon: AppIcons.inbox_outlined,
            tint: pendingCount > 0 ? colors.primary : colors.textTertiary,
            value: '$pendingCount',
            label: '待我处理',
            semanticLabel: pendingSemanticLabel,
            isLoading: isLoading,
            hasLoadError: hasLoadError,
            onPressed: onOpenPending,
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: AppStatTile(
            backgroundColor: tileColor,
            key: ValueKey('spaces-task-filter-$unclaimedLabel'),
            icon: AppIcons.groups_outlined,
            tint: unclaimedCount > 0 ? AppColors.warning : colors.textTertiary,
            value: '$unclaimedCount',
            label: unclaimedLabel,
            semanticLabel: '$unclaimedLabel，$unclaimedCount 项共享任务',
            onPressed: onOpenUnclaimed,
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: AppStatTile(
            backgroundColor: tileColor,
            key: ValueKey('spaces-task-filter-$mineLabel'),
            icon: AppIcons.check_circle_outline,
            tint: mineCount > 0 ? colors.success : colors.textTertiary,
            value: '$mineCount',
            label: mineLabel,
            semanticLabel: '$mineLabel，$mineCount 项共享任务',
            onPressed: onOpenMine,
          ),
        ),
      ],
    );
  }
}
