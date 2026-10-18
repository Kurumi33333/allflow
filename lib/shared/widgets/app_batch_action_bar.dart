import 'package:allflow/core/theme/app_bottom_nav_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

class AppBatchActionBarItem {
  const AppBatchActionBarItem({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.destructive = false,
  });

  final IconData icon;
  final String label;

  /// Null renders the action disabled.
  final VoidCallback? onPressed;
  final bool destructive;
}

/// Floating action bar that takes the bottom navigation's place while a list
/// is in multi-select mode. Shares the nav bar's geometry so the swap is
/// seamless.
class AppBatchActionBar extends StatelessWidget {
  const AppBatchActionBar({super.key, required this.items});

  final List<AppBatchActionBarItem> items;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppColors.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: AppBottomNavTokens.barHorizontalMargin,
        right: AppBottomNavTokens.barHorizontalMargin,
        bottom: bottomInset + AppBottomNavTokens.barBottomGap,
      ),
      child: Container(
        height: AppBottomNavTokens.barHeight,
        padding: const EdgeInsets.all(AppBottomNavTokens.barPadding),
        decoration: ShapeDecoration(
          color: colors.surfaceRaised,
          shape: AppShapes.smoothRect(AppBottomNavTokens.surfaceRadius),
          shadows: AppShadows.surfaceCard(isDark),
        ),
        child: Row(
          children: [
            for (final item in items)
              Expanded(child: _BatchActionButton(item: item)),
          ],
        ),
      ),
    );
  }
}

class _BatchActionButton extends StatelessWidget {
  const _BatchActionButton({required this.item});

  final AppBatchActionBarItem item;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final enabled = item.onPressed != null;
    final color = !enabled
        ? colors.textTertiary.withValues(alpha: 0.5)
        : item.destructive
            ? colors.error
            : colors.textPrimary;
    return AppPressableSurface(
      onPressed: item.onPressed,
      semanticLabel: item.label,
      backgroundColor: Colors.transparent,
      customBorder: AppShapes.smoothRect(AppBottomNavTokens.indicatorRadius),
      constraints: const BoxConstraints(
        minHeight: AppBottomNavTokens.itemMinHeight,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(item.icon, color: color, size: AppBottomNavTokens.iconSize),
          const SizedBox(height: AppSpacing.micro),
          Text(
            item.label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
