import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

class AppSegmentedControlItem<T> {
  const AppSegmentedControlItem({
    required this.value,
    required this.label,
    this.trailing,
  });

  final T value;
  final String label;
  final Widget? trailing;
}

class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.size = AppActionSize.md,
  });

  final List<AppSegmentedControlItem<T>> items;
  final T value;
  final ValueChanged<T> onChanged;
  final AppActionSize size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: AppActionTokens.segmentedHeight(size),
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceSecondary
            : AppColors.surfaceOverlay.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppRadius.button),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
        ),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: _SegmentItem<T>(
                item: item,
                selected: item.value == value,
                size: size,
                onTap: () => onChanged(item.value),
                activeColor: colorScheme.primary,
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentItem<T> extends StatelessWidget {
  const _SegmentItem({
    required this.item,
    required this.selected,
    required this.size,
    required this.onTap,
    required this.activeColor,
  });

  final AppSegmentedControlItem<T> item;
  final bool selected;
  final AppActionSize size;
  final VoidCallback onTap;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foregroundColor =
        selected ? activeColor : Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: AppPressableSurface(
        onPressed: onTap,
        overlayColor: Colors.transparent,
        backgroundColor: selected
            ? (isDark
                ? AppColors.darkSurfaceRaised
                : AppColors.surfaceRaised.withValues(alpha: 0.96))
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.button),
        boxShadow: selected ? AppShadows.cardSoft : null,
        constraints: BoxConstraints(
          minHeight:
              AppActionTokens.segmentedHeight(size) - (AppSpacing.xs * 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                item.label,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.button.copyWith(
                  fontWeight: FontWeight.w600,
                  color: foregroundColor,
                ),
              ),
            ),
            if (item.trailing != null) ...[
              const SizedBox(width: AppSpacing.xs),
              item.trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
