import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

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
  }) : assert(items.length > 0);

  static const selectedIndicatorMotionKey =
      Key('app-segmented-control-selected-indicator-motion');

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
      decoration: ShapeDecoration(
        color: isDark
            ? AppColors.darkSurfaceSecondary
            : AppColors.surfaceOverlay.withValues(alpha: 0.2),
        shape: AppShapes.smoothRect(
          AppRadius.button,
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
          ),
        ),
      ),
      child: Stack(
        children: [
          SingleMotionBuilder(
            key: selectedIndicatorMotionKey,
            motion: AppMotion.segmentedControlIndicatorMotion(context),
            value: _selectedIndex.toDouble(),
            builder: (context, progress, child) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 1 / items.length,
                heightFactor: 1,
                child: FractionalTranslation(
                  translation: Offset(progress, 0),
                  child: child,
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceRaised
                      : AppColors.surfaceRaised.withValues(alpha: 0.96),
                  shape: AppShapes.smoothRect(AppRadius.button),
                ),
              ),
            ),
          ),
          Row(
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
        ],
      ),
    );
  }

  int get _selectedIndex {
    final selectedIndex = items.indexWhere((item) => item.value == value);
    return selectedIndex < 0 ? 0 : selectedIndex;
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
    final foregroundColor =
        selected ? activeColor : Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: AppPressableSurface(
        onPressed: onTap,
        overlayColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        customBorder: AppShapes.smoothRect(AppRadius.button),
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
