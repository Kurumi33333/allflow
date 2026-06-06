import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class PermissionGuideFeatureItem extends StatelessWidget {
  const PermissionGuideFeatureItem({
    super.key,
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: ShapeDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
              shape: AppShapes.smoothRect(AppRadius.sm),
            ),
            child: Icon(icon,
                size: AppIconTokens.iconSizeSm,
                color: theme.colorScheme.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            text,
            style: AppTypography.label.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
