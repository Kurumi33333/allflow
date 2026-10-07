import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:flutter/material.dart';

class TaskCategoryFilterChips extends StatelessWidget {
  const TaskCategoryFilterChips({
    super.key,
    required this.selectedKey,
    required this.onChanged,
  });

  final String selectedKey;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [
      const _FilterItem(key: TaskCategoryPresets.allKey, label: '全部'),
      for (final category in TaskCategoryPresets.all)
        _FilterItem(key: category.key, label: category.name),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            AppChip(
              label: items[index].label,
              selected: selectedKey == items[index].key,
              leading: items[index].key == TaskCategoryPresets.allKey
                  ? Icon(
                      AppIcons.crop_square_rounded,
                      size: AppActionTokens.iconSize(AppActionSize.sm),
                    )
                  : Icon(
                      AppTaskCategoryTokens.icon(items[index].key),
                      size: AppActionTokens.iconSize(AppActionSize.sm),
                    ),
              variant: AppChipVariant.course,
              size: AppActionSize.sm,
              onTap: () => onChanged(items[index].key),
            ),
            if (index < items.length - 1) const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _FilterItem {
  const _FilterItem({required this.key, required this.label});

  final String key;
  final String label;
}
