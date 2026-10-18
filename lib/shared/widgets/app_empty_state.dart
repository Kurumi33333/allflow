import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/shared/widgets/app_motion_opacity.dart';
import 'package:motor/motor.dart';

enum AppEmptyStateVariant { standard, quiet, inline }

class AppEmptyState extends StatelessWidget {
  static const quietShellKey = ValueKey('app-empty-state-shell-quiet');
  static const inlineShellKey = ValueKey('app-empty-state-shell-inline');
  static const standardShellKey = ValueKey('app-empty-state-shell-standard');

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.supportingText,
    this.actionLabel,
    this.onAction,
    this.variant = AppEmptyStateVariant.standard,
  });

  final IconData icon;
  final String message;
  final String? supportingText;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AppEmptyStateVariant variant;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppColors.of(context);
    final isInline = variant == AppEmptyStateVariant.inline;
    final isQuiet = variant != AppEmptyStateVariant.standard;
    final badgeBackgroundColor =
        isQuiet ? colors.surfaceMuted : colors.primaryLight;
    final badgeIconColor = isQuiet ? colors.textTertiary : colors.primary;
    final iconBadge = AppIconBadge(
      icon: icon,
      backgroundColor: badgeBackgroundColor,
      iconColor: badgeIconColor,
      shape: AppIconBadgeShape.circle,
      size: isInline ? AppIconTokens.badgeSizeSm : AppIconTokens.badgeSizeLg,
      iconSize: isInline ? AppIconTokens.iconSizeSm : AppIconTokens.iconSizeLg,
    );

    if (isInline) {
      return SizedBox(
        key: inlineShellKey,
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              iconBadge,
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (supportingText != null) ...[
                      const SizedBox(height: AppSpacing.xs2),
                      Text(
                        supportingText!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(width: AppSpacing.xs),
                AppButton(
                  onPressed: onAction,
                  label: actionLabel!,
                  variant: AppActionVariant.tertiary,
                  size: AppActionSize.sm,
                  expand: false,
                ),
              ],
            ],
          ),
        ),
      );
    }

    final content = _AppEmptyStateEntrance(
      badge: iconBadge,
      body: _buildBody(isDark),
    );

    if (isQuiet) {
      return SizedBox(
        key: quietShellKey,
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPadding,
            vertical: AppSpacing.lg,
          ),
          child: content,
        ),
      );
    }

    return Container(
      key: standardShellKey,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.lg,
      ),
      decoration: ShapeDecoration(
        color: isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
        shape: AppShapes.smoothRect(
          AppRadius.card,
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
          ),
        ),
        shadows: isDark ? null : AppShadows.surfaceCardInline,
      ),
      child: content,
    );
  }

  Widget _buildBody(bool isDark) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium.copyWith(
            color:
                isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        if (supportingText != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            supportingText!,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: AppSpacing.md),
          AppButton(
            onPressed: onAction,
            label: actionLabel!,
            variant: AppActionVariant.tertiary,
            size: AppActionSize.sm,
            expand: false,
          ),
        ],
      ],
    );
  }
}

/// Fades the empty state in with a small rise while its badge springs up.
class _AppEmptyStateEntrance extends StatelessWidget {
  const _AppEmptyStateEntrance({required this.badge, required this.body});

  static const double _riseOffset = AppSpacing.sm;
  static const double _badgeEnterScale = 0.7;

  final Widget badge;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return SingleMotionBuilder(
      motion: AppMotion.motion(context, AppMotionPreset.effect),
      from: AppMotion.hiddenProgress,
      value: AppMotion.visibleProgress,
      builder: (context, progress, _) => AppMotionOpacityValue(
        value: progress,
        child: Transform.translate(
          offset: Offset(0, _riseOffset * (1 - progress)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.scale(
                scale: _badgeEnterScale + (1 - _badgeEnterScale) * progress,
                child: badge,
              ),
              const SizedBox(height: AppSpacing.md),
              body,
            ],
          ),
        ),
      ),
    );
  }
}
