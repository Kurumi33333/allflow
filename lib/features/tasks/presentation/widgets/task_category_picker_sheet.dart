import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:flutter/material.dart';

Future<TaskCategory?> showTaskCategoryPickerSheet({
  required BuildContext context,
  required TaskCategory selected,
}) {
  return showModalBottomSheet<TaskCategory>(
    context: context,
    shape: AppShapes.smoothRectOnly(
      topLeft: AppRadius.sheet,
      topRight: AppRadius.sheet,
    ),
    builder: (_) => _TaskCategoryPickerSheet(selected: selected),
  );
}

class _TaskCategoryPickerSheet extends StatelessWidget {
  const _TaskCategoryPickerSheet({required this.selected});

  final TaskCategory selected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.viewPaddingOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '任务分类',
            style: AppTypography.cardTitle.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final category in TaskCategoryPresets.all)
                AppChip(
                  label: category.name,
                  leading: Icon(AppTaskCategoryTokens.icon(category.key)),
                  selected: category.key == selected.key,
                  variant: AppChipVariant.course,
                  size: AppActionSize.sm,
                  onTap: () => Navigator.of(context).pop(category),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
