import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SyncStatusBanner extends StatelessWidget {
  const SyncStatusBanner({
    super.key,
    required this.status,
  });

  final SyncRuntimeStatus status;

  @override
  Widget build(BuildContext context) {
    if (!status.isSyncing) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppColors.of(context);
    final title = switch (status.phase) {
      SyncPhase.pushing => '上传中',
      SyncPhase.pulling => '同步中',
      SyncPhase.idle => '',
    };
    final total = status.total;
    final progressLabel =
        total != null && total > 0 ? '${status.completed}/$total' : null;

    return IgnorePointer(
      child: Container(
        decoration: ShapeDecoration(
          color: colors.surfaceRaised,
          shape: AppShapes.smoothRect(AppRadius.chip),
          shadows: AppShadows.surfaceCard(isDark),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            status.progress == null
                ? const CupertinoActivityIndicator(
                    radius: (AppSpacing.md + AppSpacing.xs) / 2,
                  )
                : CupertinoActivityIndicator.partiallyRevealed(
                    radius: (AppSpacing.md + AppSpacing.xs) / 2,
                    progress: status.progress!,
                  ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              title,
              style: AppTypography.labelBold.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (progressLabel != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Text(
                progressLabel,
                style: AppTypography.caption.copyWith(
                  color: colors.textTertiary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
