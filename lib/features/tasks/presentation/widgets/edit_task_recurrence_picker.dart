import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_bottom_panel_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
import 'package:allflow/shared/widgets/app_bottom_action_sheet.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TaskRecurrenceSelection {
  const TaskRecurrenceSelection(this.rule);

  final TaskRecurrenceRule? rule;
}

Future<TaskRecurrenceSelection?> showEditTaskRecurrencePicker({
  required BuildContext context,
  required TaskRecurrenceRule? initialRule,
}) {
  return showAppBottomSheet<TaskRecurrenceSelection>(
    context: context,
    builder: (context) => _EditTaskRecurrenceSheet(initialRule: initialRule),
  );
}

enum _RecurrenceChoice { none, daily, weekly, monthly, custom }

class _EditTaskRecurrenceSheet extends StatefulWidget {
  const _EditTaskRecurrenceSheet({required this.initialRule});

  static const sheetKey = Key('edit-task-recurrence-sheet');

  final TaskRecurrenceRule? initialRule;

  @override
  State<_EditTaskRecurrenceSheet> createState() =>
      _EditTaskRecurrenceSheetState();
}

class _EditTaskRecurrenceSheetState extends State<_EditTaskRecurrenceSheet> {
  late _RecurrenceChoice _choice;
  late TaskRecurrenceUnit _customUnit;
  late final TextEditingController _intervalController;

  @override
  void initState() {
    super.initState();
    final rule = widget.initialRule;
    _choice = _choiceFor(rule);
    _customUnit = rule?.unit ?? TaskRecurrenceUnit.day;
    _intervalController = TextEditingController(
      text: rule?.interval.toString() ?? '2',
    );
  }

  @override
  void dispose() {
    _intervalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppBottomActionSheet(
      key: _EditTaskRecurrenceSheet.sheetKey,
      height: AppBottomPanelTokens.recurrencePickerHeight,
      actions: Row(
        children: [
          Expanded(
            child: AppButton(
              label: '取消',
              size: AppActionSize.sm,
              variant: AppActionVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppButton(
              label: '完成',
              size: AppActionSize.sm,
              onPressed: _submit,
            ),
          ),
        ],
      ),
      children: [
        SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('重复任务', style: AppTypography.sectionTitle),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _choiceChip(_RecurrenceChoice.none, '不重复'),
                    _choiceChip(_RecurrenceChoice.daily, '每天'),
                    _choiceChip(_RecurrenceChoice.weekly, '每周'),
                    _choiceChip(_RecurrenceChoice.monthly, '每月'),
                    _choiceChip(_RecurrenceChoice.custom, '自定义'),
                  ],
                ),
                if (_choice == _RecurrenceChoice.custom) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    '自定义规则',
                    style: AppTypography.captionBold.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    key: const Key('edit-task-recurrence-interval-input'),
                    controller: _intervalController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: '间隔',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppSegmentedControl<TaskRecurrenceUnit>(
                    size: AppActionSize.sm,
                    value: _customUnit,
                    onChanged: (unit) => setState(() => _customUnit = unit),
                    items: const [
                      AppSegmentedControlItem(
                        value: TaskRecurrenceUnit.day,
                        label: '天',
                      ),
                      AppSegmentedControlItem(
                        value: TaskRecurrenceUnit.week,
                        label: '周',
                      ),
                      AppSegmentedControlItem(
                        value: TaskRecurrenceUnit.month,
                        label: '月',
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _choiceChip(_RecurrenceChoice choice, String label) {
    return AppChip(
      label: label,
      selected: _choice == choice,
      onTap: () => setState(() => _choice = choice),
    );
  }

  void _submit() {
    Navigator.of(context).pop(TaskRecurrenceSelection(_selectedRule()));
  }

  TaskRecurrenceRule? _selectedRule() {
    return switch (_choice) {
      _RecurrenceChoice.none => null,
      _RecurrenceChoice.daily => TaskRecurrenceRule.daily(),
      _RecurrenceChoice.weekly => TaskRecurrenceRule.weekly(),
      _RecurrenceChoice.monthly => TaskRecurrenceRule.monthly(),
      _RecurrenceChoice.custom => TaskRecurrenceRule.custom(
          interval: int.tryParse(_intervalController.text) ?? 1,
          unit: _customUnit,
        ),
    };
  }

  _RecurrenceChoice _choiceFor(TaskRecurrenceRule? rule) {
    if (rule == null) return _RecurrenceChoice.none;
    return switch (rule.type) {
      TaskRecurrenceType.daily => _RecurrenceChoice.daily,
      TaskRecurrenceType.weekly => _RecurrenceChoice.weekly,
      TaskRecurrenceType.monthly => _RecurrenceChoice.monthly,
      TaskRecurrenceType.custom => _RecurrenceChoice.custom,
    };
  }
}
