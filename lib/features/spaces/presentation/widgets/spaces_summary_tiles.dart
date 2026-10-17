import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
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
    return Row(
      children: [
        Expanded(
          child: _SpacesSummaryTile(
            key: pendingKey,
            icon: AppIcons.inbox_outlined,
            tint: pendingCount > 0 ? colors.primary : colors.textTertiary,
            count: pendingCount,
            label: '待我处理',
            semanticLabel: pendingSemanticLabel,
            isLoading: isLoading,
            hasLoadError: hasLoadError,
            onPressed: onOpenPending,
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: _SpacesSummaryTile(
            key: ValueKey('spaces-task-filter-$unclaimedLabel'),
            icon: AppIcons.groups_outlined,
            tint: unclaimedCount > 0 ? AppColors.warning : colors.textTertiary,
            count: unclaimedCount,
            label: unclaimedLabel,
            semanticLabel: '$unclaimedLabel，$unclaimedCount 项共享任务',
            onPressed: onOpenUnclaimed,
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: _SpacesSummaryTile(
            key: ValueKey('spaces-task-filter-$mineLabel'),
            icon: AppIcons.check_circle_outline,
            tint: mineCount > 0 ? colors.success : colors.textTertiary,
            count: mineCount,
            label: mineLabel,
            semanticLabel: '$mineLabel，$mineCount 项共享任务',
            onPressed: onOpenMine,
          ),
        ),
      ],
    );
  }
}

class _SpacesSummaryTile extends StatelessWidget {
  const _SpacesSummaryTile({
    super.key,
    required this.icon,
    required this.tint,
    required this.count,
    required this.label,
    required this.semanticLabel,
    required this.onPressed,
    this.isLoading = false,
    this.hasLoadError = false,
  });

  final IconData icon;
  final Color tint;
  final int count;
  final String label;
  final String semanticLabel;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool hasLoadError;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final Widget trailing = isLoading
        ? SizedBox.square(
            dimension: AppSpacing.md2,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              semanticsLabel: semanticLabel,
            ),
          )
        : hasLoadError
            ? Icon(
                AppIcons.restart_alt_outlined,
                size: AppSpacing.lg,
                color: colors.error,
              )
            : Text(
                '$count',
                style: AppTypography.headlineMedium.copyWith(
                  fontSize: InboxPageTokens.summaryCountSize,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              );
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
              trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.xs2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
