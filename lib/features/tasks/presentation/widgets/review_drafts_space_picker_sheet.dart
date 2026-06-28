import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

class ReviewDraftsSpacePickerSheet extends StatelessWidget {
  const ReviewDraftsSpacePickerSheet({
    super.key,
    required this.spaces,
  });

  final List<Space> spaces;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final subtitleColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '选择要发布的空间',
          style: AppTypography.sectionTitle.copyWith(color: titleColor),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final space in spaces)
          AppPressableSurface(
            onPressed: () => Navigator.of(context).maybePop(space),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  space.name,
                  style: AppTypography.cardTitle.copyWith(color: titleColor),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  space.type,
                  style: AppTypography.bodySmall.copyWith(color: subtitleColor),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
