import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

class AppTextAction extends StatelessWidget {
  const AppTextAction({
    super.key,
    required this.label,
    this.onPressed,
    this.semanticLabel,
    this.alignment = Alignment.center,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isEnabled
        ? (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)
        : AppColors.disabledText;

    return AppPressableSurface(
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? label,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Text(
        label,
        style: AppTypography.button.copyWith(color: color),
      ),
    );
  }
}
