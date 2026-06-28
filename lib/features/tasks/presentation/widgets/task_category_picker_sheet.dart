import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

Future<TaskCategory?> showTaskCategoryPickerSheet({
  required BuildContext context,
  required TaskCategory selected,
}) {
  return showAppBottomSheet<TaskCategory>(
    context: context,
    builder: (_) => AppBottomSheetScaffold(
      child: _TaskCategoryPickerSheet(selected: selected),
    ),
  );
}

class _TaskCategoryPickerSheet extends StatelessWidget {
  const _TaskCategoryPickerSheet({required this.selected});

  final TaskCategory selected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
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
        LayoutBuilder(
          builder: (context, constraints) {
            final optionWidth = AppTaskCategoryTokens.pickerOptionWidthFor(
              constraints.maxWidth,
            );
            return Wrap(
              spacing: AppSpacing.md3,
              runSpacing: AppSpacing.md,
              children: [
                for (final category in TaskCategoryPresets.all)
                  _TaskCategoryIconOption(
                    width: optionWidth,
                    category: category,
                    selected: category.key == selected.key,
                    onTap: () => Navigator.of(context).pop(category),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _TaskCategoryIconOption extends StatelessWidget {
  const _TaskCategoryIconOption({
    required this.width,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final double width;
  final TaskCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = AppTaskCategoryTokens.pickerIconForeground(category.key);
    final labelColor = selected
        ? iconColor
        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);

    return SizedBox(
      width: width,
      child: AppPressableSurface(
        onPressed: onTap,
        selected: selected,
        semanticLabel: '选择${category.name}分类',
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppTaskCategoryTokens.pickerIconSize,
              height: AppTaskCategoryTokens.pickerIconSize,
              decoration: ShapeDecoration(
                color: AppTaskCategoryTokens.pickerIconBackground(
                  context,
                  category.key,
                  selected: selected,
                ),
                shape: AppShapes.circle(
                  side: BorderSide(
                    color: AppTaskCategoryTokens.pickerIconBorder(
                      context,
                      category.key,
                      selected: selected,
                    ),
                    width: selected
                        ? AppTaskCategoryTokens.pickerSelectedBorderWidth
                        : AppSpacing.micro,
                  ),
                ),
              ),
              child: Icon(
                AppTaskCategoryTokens.icon(category.key),
                color: iconColor,
                size: AppTaskCategoryTokens.pickerIconGlyphSize,
              ),
            ),
            const SizedBox(height: AppSpacing.xs2),
            Text(
              category.name,
              style: AppTypography.chipText.copyWith(color: labelColor),
            ),
          ],
        ),
      ),
    );
  }
}
