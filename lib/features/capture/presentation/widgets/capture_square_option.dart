import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'capture_tokens.dart';

class CaptureSquareOption extends StatelessWidget {
  const CaptureSquareOption({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.onTap,
    this.showLabel = true,
    this.isCircular = false,
    this.size = CaptureTokens.quickRoundActionSize,
    this.semanticsLabel,
    this.tooltip,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final VoidCallback onTap;
  final bool showLabel;
  final bool isCircular;
  final double size;
  final String? semanticsLabel;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final semantic = semanticsLabel ?? title;

    if (isCircular) {
      return AppRoundIconAction(
        icon: icon,
        tooltip: tooltip ?? semantic,
        semanticLabel: semantic,
        onPressed: onTap,
        variant: AppActionVariant.secondary,
        buttonSize: size,
        iconSize: CaptureTokens.quickRoundActionIconSize,
      );
    }

    return Semantics(
      button: true,
      label: semantic,
      child: Tooltip(
        message: tooltip ?? semantic,
        child: Material(
          color: Colors.transparent,
          child: AppPressableSurface(
            onPressed: onTap,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            backgroundColor:
                isDark ? AppColors.darkSurfaceRaised : Colors.white,
            borderSide: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: AppColors.textPrimary.withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset:
                          const Offset(0, CaptureTokens.quickActionShadowOffsetY),
                    ),
                  ],
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md3),
                  decoration:
                      BoxDecoration(color: bgColor, shape: BoxShape.circle),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                if (showLabel) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    title,
                    style: AppTypography.cardTitle.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
