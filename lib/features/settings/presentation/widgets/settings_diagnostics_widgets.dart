import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

class SettingsDiagnosticsRow extends StatelessWidget {
  const SettingsDiagnosticsRow({
    super.key,
    required this.label,
    required this.value,
    required this.healthy,
  });

  final String label;
  final String value;
  final bool healthy;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final valueColor = healthy
        ? (isDark ? AppColors.darkPrimary : AppColors.primary)
        : (isDark ? AppColors.darkError : AppColors.error);

    return Container(
      constraints: const BoxConstraints(
        minHeight: AppActionTokens.settingsRowHeight,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.sm,
      ),
      decoration: ShapeDecoration(
        color: isDark ? AppColors.darkSurfaceSecondary : AppColors.surface,
        shape: AppShapes.smoothRect(AppRadius.sm),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.cardTitle.copyWith(
                color:
                    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: AppTypography.meta.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsDiagnosticsLoading extends StatelessWidget {
  const SettingsDiagnosticsLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: AppActionTokens.settingsRowHeight,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class SettingsDiagnosticsGuidance extends StatelessWidget {
  const SettingsDiagnosticsGuidance({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background =
        isDark ? AppColors.darkSurfaceSecondary : AppColors.surface;
    final titleColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final messageColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: ShapeDecoration(
        color: background,
        shape: AppShapes.smoothRect(AppRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.cardTitle.copyWith(color: titleColor),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            style: AppTypography.meta.copyWith(color: messageColor),
          ),
        ],
      ),
    );
  }
}

class SettingsDiagnosticsError extends StatelessWidget {
  const SettingsDiagnosticsError({
    super.key,
    required this.message,
    required this.onRefresh,
  });

  final String message;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          message,
          style: AppTypography.meta.copyWith(color: AppColors.error),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: '重新读取',
          variant: AppActionVariant.secondary,
          size: AppActionSize.md,
          onPressed: onRefresh,
        ),
      ],
    );
  }
}
