import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

enum AppMetaBadgeVariant {
  neutral,
  category,
  collaborative,
  overdue,
  important,
  analyzing,
  muted,
}

class AppMetaBadge extends StatelessWidget {
  const AppMetaBadge({
    super.key,
    required this.label,
    this.leading,
    this.categoryKey,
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

  factory AppMetaBadge.category({
    Key? key,
    required String label,
    required String categoryKey,
    Widget? leading,
  }) {
    return AppMetaBadge(
      key: key,
      label: label,
      leading: leading ?? Icon(AppTaskCategoryTokens.icon(categoryKey)),
      categoryKey: categoryKey,
      variant: AppMetaBadgeVariant.category,
    );
  }

  factory AppMetaBadge.overdue({Key? key}) {
    return AppMetaBadge(
      key: key,
      label: '已逾期',
      leading: Icon(AppIcons.warning_amber),
      variant: AppMetaBadgeVariant.overdue,
    );
  }

  factory AppMetaBadge.important({Key? key}) {
    return AppMetaBadge(
      key: key,
      label: '重要',
      leading: Icon(AppIcons.star),
      variant: AppMetaBadgeVariant.important,
    );
  }

  factory AppMetaBadge.analyzing({Key? key}) {
    return AppMetaBadge(
      key: key,
      label: '分析中...',
      variant: AppMetaBadgeVariant.analyzing,
    );
  }

  final String label;
  final Widget? leading;
  final String? categoryKey;
  final AppMetaBadgeVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = _resolveColors(context);
    final effectiveLeading = variant == AppMetaBadgeVariant.analyzing
        ? _AnalyzingBadgeSpinner(color: colors.$2)
        : leading;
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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (effectiveLeading != null) ...[
            IconTheme(
              data: IconThemeData(
                color: colors.$2,
                size: AppSpacing.md3,
              ),
              child: effectiveLeading,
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

  (Color, Color) _resolveColors(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppColors.of(context);
    return switch (variant) {
      AppMetaBadgeVariant.neutral => (
          colors.surfaceMuted,
          colors.textSecondary,
        ),
      AppMetaBadgeVariant.category =>
        AppTaskCategoryTokens.badgeColors(context, categoryKey),
      AppMetaBadgeVariant.collaborative => (
          isDark ? AppColors.darkPrimaryLight : AppColors.sharedBg,
          isDark ? AppColors.darkPrimary : AppColors.sharedFg,
        ),
      AppMetaBadgeVariant.overdue => (
          colors.errorSoft,
          colors.error,
        ),
      AppMetaBadgeVariant.important => (
          colors.warningSoft,
          colors.warning,
        ),
      AppMetaBadgeVariant.analyzing => (
          isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
          isDark ? AppColors.darkPrimary : AppColors.primary,
        ),
      AppMetaBadgeVariant.muted => (
          colors.surfaceMuted,
          colors.textTertiary,
        ),
    };
  }
}

class _AnalyzingBadgeSpinner extends StatelessWidget {
  const _AnalyzingBadgeSpinner({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppSpacing.md3,
      child: CircularProgressIndicator(
        strokeWidth: AppSpacing.micro,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}
