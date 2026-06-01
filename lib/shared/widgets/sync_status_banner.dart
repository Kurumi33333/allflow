import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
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
    final progress = status.progress;
    final title = switch (status.phase) {
      SyncPhase.pushing => '正在上传到 Supabase，请不要退出软件',
      SyncPhase.pulling => '正在同步 Supabase 数据，请不要退出软件',
      SyncPhase.idle => '',
    };

    final percent = progress == null ? null : (progress * 100).round();
    final detail = percent == null
        ? '同步中'
        : '$percent% (${status.completed}/${status.total})';
    final backgroundColor =
        isDark ? AppColors.darkSurfaceRaised : AppColors.card;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryTextColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final iconColor = isDark ? AppColors.darkInfo : AppColors.info;

    return IgnorePointer(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: borderColor),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.square(
                    dimension: AppSpacing.lg,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: AppSpacing.micro,
                    ),
                  ),
                  Icon(
                    AppIcons.restart_alt_outlined,
                    size: AppSpacing.sm2,
                    color: iconColor,
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTypography.captionBold.copyWith(color: textColor),
                    ),
                    const SizedBox(height: AppSpacing.micro),
                    Text(
                      detail,
                      style: AppTypography.caption.copyWith(
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
