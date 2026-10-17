import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_stat_tile_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

/// iOS 提醒事项风格的统计方块：着色圆形图标、大号数值和标签。
class AppStatTile extends StatelessWidget {
  const AppStatTile({
    super.key,
    required this.icon,
    required this.tint,
    required this.value,
    required this.label,
    required this.semanticLabel,
    this.onPressed,
    this.isLoading = false,
    this.hasLoadError = false,
    this.backgroundColor,
  });

  final IconData icon;
  final Color tint;
  final String value;
  final String label;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool hasLoadError;

  /// Overrides the tile fill (defaults to `surfaceRaised`).
  final Color? backgroundColor;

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
                value,
                style: AppTypography.headlineMedium.copyWith(
                  fontSize: AppStatTileTokens.countSize,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              );
    return AppPressableSurface(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      backgroundColor: backgroundColor ?? colors.surfaceRaised,
      customBorder: AppShapes.smoothRect(AppStatTileTokens.radius),
      padding: const EdgeInsets.all(AppStatTileTokens.padding),
      alignment: Alignment.topLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppStatTileTokens.iconCircle,
                height: AppStatTileTokens.iconCircle,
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
