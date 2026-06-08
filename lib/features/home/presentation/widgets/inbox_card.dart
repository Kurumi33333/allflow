import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:flutter/material.dart';

/// Reusable card container for inbox task groups.
/// Wraps child rows with consistent surface, border, radius, and dividers.
class InboxCard extends StatelessWidget {
  const InboxCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
        shape: AppShapes.smoothRect(
          InboxPageTokens.cardRadius,
          side: BorderSide(
            color: (isDark ? AppColors.darkBorder : AppColors.borderSubtle)
                .withValues(
              alpha: InboxPageTokens.cardBorderAlpha,
            ),
          ),
        ),
      ),
      child: child,
    );
  }

  /// Builds a Column of [items] separated by dividers.
  /// Each item is wrapped in [builder]; dividers use [dividerIndent].
  static Widget separated({
    required int count,
    required Widget Function(int index) builder,
    double dividerIndent = 0,
    bool showDivider = true,
    Color? dividerColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(count, (index) {
        final isLast = index == count - 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            builder(index),
            if (showDivider && !isLast)
              Divider(
                height: 1,
                indent: dividerIndent,
                color: dividerColor ?? AppColors.divider,
              ),
          ],
        );
      }),
    );
  }
}
