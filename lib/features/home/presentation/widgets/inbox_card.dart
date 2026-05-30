import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Reusable card container for inbox task groups.
/// Wraps child rows with consistent surface, border, radius, and dividers.
class InboxCard extends StatelessWidget {
  const InboxCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.borderSubtle.withValues(alpha: 0.7),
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
  }) {
    return Column(
      children: List.generate(count, (index) {
        final isLast = index == count - 1;
        return Column(
          children: [
            builder(index),
            if (showDivider && !isLast)
              Divider(
                height: 1,
                indent: dividerIndent,
                color: AppColors.divider,
              ),
          ],
        );
      }),
    );
  }
}
