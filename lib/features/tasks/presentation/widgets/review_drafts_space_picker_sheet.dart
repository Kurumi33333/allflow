import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/space.dart';
import 'package:flutter/material.dart';

class ReviewDraftsSpacePickerSheet extends StatelessWidget {
  const ReviewDraftsSpacePickerSheet({
    super.key,
    required this.spaces,
  });

  final List<Space> spaces;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.md),
          Container(
            width: 40,
            height: 4,
            decoration: ShapeDecoration(
              color: Theme.of(context).dividerTheme.color,
              shape: AppShapes.smoothRect(AppRadius.sm),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '选择要发布的空间',
            style: AppTypography.sectionTitle.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ...spaces.map(
            (space) => ListTile(
              title: Text(space.name),
              subtitle: Text(space.type),
              onTap: () => Navigator.of(context).maybePop(space),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
