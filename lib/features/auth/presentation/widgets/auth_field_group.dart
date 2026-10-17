import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// iOS inset-grouped card: white rounded container with hairline dividers
/// between its rows and none after the last one.
class AuthFieldGroup extends StatelessWidget {
  const AuthFieldGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.surfaceRaised,
        shape: AppShapes.smoothRect(AppSpacing.lg),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 0.5,
                indent: AppSpacing.md,
                color: colors.border,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}
