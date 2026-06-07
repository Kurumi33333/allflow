import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

enum AppMetaBadgeVariant { neutral, collaborative }

class AppMetaBadge extends StatelessWidget {
  const AppMetaBadge({
    super.key,
    required this.label,
    this.leading,
    this.variant = AppMetaBadgeVariant.neutral,
  });

  factory AppMetaBadge.collaborative({Key? key}) {
    return AppMetaBadge(
      key: key,
      label: '协同任务',
      leading: Icon(AppIcons.groups_rounded),
      variant: AppMetaBadgeVariant.collaborative,
    );
  }

  final String label;
  final Widget? leading;
  final AppMetaBadgeVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = _resolveColors(Theme.of(context).brightness);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs2,
        vertical: AppSpacing.micro,
      ),
      decoration: ShapeDecoration(
        color: colors.$1,
        shape: AppShapes.smoothRect(AppRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            IconTheme(
              data: IconThemeData(
                color: colors.$2,
                size: AppSpacing.md3,
              ),
              child: leading!,
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.micro.copyWith(
              color: colors.$2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _resolveColors(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (variant) {
      AppMetaBadgeVariant.neutral => (
          isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
          isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        ),
      AppMetaBadgeVariant.collaborative => (
          isDark ? AppColors.darkPrimaryLight : AppColors.sharedBg,
          isDark ? AppColors.darkPrimary : AppColors.sharedFg,
        ),
    };
  }
}
