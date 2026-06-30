import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_bottom_panel_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
import 'package:allflow/shared/widgets/app_bottom_action_sheet.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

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
  static const int _customIntervalBaseMax = 30;

  late _RecurrenceChoice _choice;
  late TaskRecurrenceUnit _customUnit;
  late int _customInterval;
  late final int _customIntervalMax;
  late FixedExtentScrollController _customIntervalController;
  late FixedExtentScrollController _customUnitController;

  @override
  void initState() {
    super.initState();
    final rule = widget.initialRule;
    _choice = _choiceFor(rule);
    _customUnit = rule?.unit ?? TaskRecurrenceUnit.day;
    final initialInterval = rule?.interval ?? 2;
    _customInterval = initialInterval < 1 ? 1 : initialInterval;
    _customIntervalMax = _customInterval > _customIntervalBaseMax
        ? _customInterval
        : _customIntervalBaseMax;
    _customIntervalController = FixedExtentScrollController(
      initialItem: _customInterval - 1,
    );
    _customUnitController = FixedExtentScrollController(
      initialItem: TaskRecurrenceUnit.values.indexOf(_customUnit),
    );
  }

  @override
  void dispose() {
    _customIntervalController.dispose();
    _customUnitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppBottomActionSheet(
      surfaceKey: _EditTaskRecurrenceSheet.sheetKey,
      height: _choice == _RecurrenceChoice.custom
          ? AppBottomPanelTokens.recurrencePickerCustomHeight
          : AppBottomPanelTokens.recurrencePickerCompactHeight,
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
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('重复任务', style: AppTypography.sectionTitle),
              const SizedBox(height: AppSpacing.md),
              AppSegmentedControl<_RecurrenceChoice>(
                size: AppActionSize.sm,
                value: _choice,
                onChanged: (choice) => setState(() => _choice = choice),
                items: const [
                  AppSegmentedControlItem(
                    value: _RecurrenceChoice.none,
                    label: '不重复',
                  ),
                  AppSegmentedControlItem(
                    value: _RecurrenceChoice.daily,
                    label: '每天',
                  ),
                  AppSegmentedControlItem(
                    value: _RecurrenceChoice.weekly,
                    label: '每周',
                  ),
                  AppSegmentedControlItem(
                    value: _RecurrenceChoice.monthly,
                    label: '每月',
                  ),
                  AppSegmentedControlItem(
                    value: _RecurrenceChoice.custom,
                    label: '自定义',
                  ),
                ],
              ),
              if (_choice == _RecurrenceChoice.custom) ...[
                const SizedBox(height: AppSpacing.lg),
                _CustomRecurrencePanel(
                  isDark: isDark,
                  intervalController: _customIntervalController,
                  unitController: _customUnitController,
                  intervalMax: _customIntervalMax,
                  onIntervalChanged: (interval) =>
                      setState(() => _customInterval = interval),
                  onUnitChanged: (unit) => setState(() => _customUnit = unit),
                ),
              ],
            ],
          ),
        ),
      ],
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
          interval: _customInterval,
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

class _CustomRecurrencePanel extends StatelessWidget {
  const _CustomRecurrencePanel({
    required this.isDark,
    required this.intervalController,
    required this.unitController,
    required this.intervalMax,
    required this.onIntervalChanged,
    required this.onUnitChanged,
  });

  final bool isDark;
  final FixedExtentScrollController intervalController;
  final FixedExtentScrollController unitController;
  final int intervalMax;
  final ValueChanged<int> onIntervalChanged;
  final ValueChanged<TaskRecurrenceUnit> onUnitChanged;

  static const motionKey = Key('edit-task-recurrence-custom-panel-motion');

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final labelColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;
    final pickerTextStyle = AppTypography.titleMedium.copyWith(
      color: colors.textPrimary,
    );
    final panel = DecoratedBox(
      decoration: ShapeDecoration(
        color: isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceMuted,
        shape: AppShapes.smoothRect(
          AppRadius.card,
          side: BorderSide(color: borderColor),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '自定义规则',
              style: AppTypography.captionBold.copyWith(color: labelColor),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              key: const Key('edit-task-recurrence-custom-wheel-row'),
              height: AppBottomPanelTokens.wheelPickerHeight,
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: intervalController,
                      itemExtent: AppBottomPanelTokens.wheelPickerItemExtent,
                      selectionOverlay:
                          const CupertinoPickerDefaultSelectionOverlay(),
                      onSelectedItemChanged: (index) =>
                          onIntervalChanged(index + 1),
                      children: [
                        for (var value = 1; value <= intervalMax; value += 1)
                          Center(
                            child: Text('$value', style: pickerTextStyle),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: unitController,
                      itemExtent: AppBottomPanelTokens.wheelPickerItemExtent,
                      selectionOverlay:
                          const CupertinoPickerDefaultSelectionOverlay(),
                      onSelectedItemChanged: (index) =>
                          onUnitChanged(TaskRecurrenceUnit.values[index]),
                      children: [
                        for (final unit in TaskRecurrenceUnit.values)
                          Center(
                            child: Text(unit.label, style: pickerTextStyle),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (AppMotion.systemReduced(context)) return panel;

    return SingleMotionBuilder(
      key: motionKey,
      motion: AppMotion.revealMotion(context),
      from: AppMotion.hiddenProgress,
      value: AppMotion.visibleProgress,
      builder: (context, progress, child) {
        final clamped = progress
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        final scale = AppMotion.recurrenceCustomPanelEnterScale +
            ((AppMotion.restScale - AppMotion.recurrenceCustomPanelEnterScale) *
                clamped);
        return Opacity(
          opacity: AppMotion.revealOpacity(clamped),
          child: Transform.scale(
            alignment: Alignment.topCenter,
            scale: scale,
            child: child,
          ),
        );
      },
      child: panel,
    );
  }
}
