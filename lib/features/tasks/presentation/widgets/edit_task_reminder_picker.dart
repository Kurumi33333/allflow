import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_bottom_panel_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_bottom_action_sheet.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

part '_edit_task_reminder_picker_builders.dart';

Future<List<int>?> showEditTaskReminderPicker({
  required BuildContext context,
  required DateTime dueAt,
  required Iterable<int> initialLeadMinutes,
}) {
  return showAppBottomSheet<List<int>>(
    context: context,
    builder: (context) => _EditTaskReminderSheet(
      dueAt: dueAt,
      initialLeadMinutes: initialLeadMinutes,
    ),
  );
}

enum _ReminderPickerMode { preset, custom }

class _EditTaskReminderSheet extends StatefulWidget {
  const _EditTaskReminderSheet({
    required this.dueAt,
    required this.initialLeadMinutes,
  });

  static const sheetKey = Key('edit-task-reminder-sheet');

  final DateTime dueAt;
  final Iterable<int> initialLeadMinutes;

  @override
  State<_EditTaskReminderSheet> createState() => _EditTaskReminderSheetState();
}

class _EditTaskReminderSheetState extends State<_EditTaskReminderSheet> {
  static const double _pickerHeight = AppBottomPanelTokens.wheelPickerHeight;
  static const double _pickerItemExtent =
      AppBottomPanelTokens.wheelPickerItemExtent;

  late final DateTime _openedAt;
  late Set<int> _selected;
  late FixedExtentScrollController _presetController;
  late FixedExtentScrollController _customValueController;
  late FixedExtentScrollController _customUnitController;

  _ReminderPickerMode _mode = _ReminderPickerMode.preset;
  late bool _includeCurrentCandidate;
  int _presetIndex = 0;
  int _customValueIndex = 0;
  TaskReminderCustomUnit _customUnit = TaskReminderCustomUnit.minute;

  bool get _deadlineHasPassed => widget.dueAt.isBefore(_openedAt);

  @override
  void initState() {
    super.initState();
    _openedAt = DateTime.now();
    _selected = normalizeRequiredTaskReminderLeadMinutes(
      widget.initialLeadMinutes,
    ).toSet();
    _includeCurrentCandidate = _selected.isEmpty;
    _presetController = FixedExtentScrollController();
    _customValueController = FixedExtentScrollController();
    _customUnitController = FixedExtentScrollController();
    if (_presetOptions.isEmpty) {
      _mode = _ReminderPickerMode.custom;
    }
  }

  @override
  void dispose() {
    _presetController.dispose();
    _customValueController.dispose();
    _customUnitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomActionSheet(
      surfaceKey: _EditTaskReminderSheet.sheetKey,
      height: _sheetHeight,
      actions: _deadlineHasPassed
          ? Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: '完成',
                    size: AppActionSize.sm,
                    onPressed: _finish,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: '添加',
                    size: AppActionSize.sm,
                    variant: AppActionVariant.secondary,
                    onPressed: _currentCandidate == null ? null : _addCurrent,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: '完成',
                    size: AppActionSize.sm,
                    onPressed: _finish,
                  ),
                ),
              ],
            ),
      children: [
        _buildHeader(context),
        const SizedBox(height: AppSpacing.md),
        _buildSelectedReminders(context),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: _pickerContentHeight,
          child: _deadlineHasPassed
              ? _buildPastDueNotice(context)
              : _mode == _ReminderPickerMode.preset
                  ? _buildPresetPicker(context)
                  : _buildCustomPickers(context),
        ),
        if (!_deadlineHasPassed) ...[
          const SizedBox(height: AppSpacing.sm),
          _buildModeAction(context),
        ],
      ],
    );
  }

  List<int> get _presetOptions {
    return schedulableTaskReminderLeadMinutes(
      dueAt: widget.dueAt,
      now: _openedAt,
      leadMinutes: taskReminderPresetLeadMinutes,
    ).where((minutes) => !_selected.contains(minutes)).toList();
  }

  int? get _currentCandidate {
    if (_mode == _ReminderPickerMode.preset) {
      final options = _presetOptions;
      if (options.isEmpty) return null;
      return options[_presetIndex.clamp(0, options.length - 1)];
    }

    final values = taskReminderCustomValuesForUnit(_customUnit);
    final value = values[_customValueIndex.clamp(0, values.length - 1)];
    final minutes = taskReminderCustomValueToMinutes(
      value: value,
      unit: _customUnit,
    );
    if (_selected.contains(minutes)) return null;
    return _isSchedulable(minutes) ? minutes : null;
  }

  List<int> get _completedLeadMinutes {
    return _visibleLeadMinutes;
  }

  List<int> get _visibleLeadMinutes {
    final values = Set<int>.from(_selected);
    final candidate = _currentCandidate;
    if (_includeCurrentCandidate && candidate != null) values.add(candidate);
    return normalizeTaskReminderLeadMinutes(values);
  }

  bool _isSchedulable(int minutes) {
    return schedulableTaskReminderLeadMinutes(
      dueAt: widget.dueAt,
      now: _openedAt,
      leadMinutes: [minutes],
    ).isNotEmpty;
  }

  void _finish() {
    Navigator.of(context).pop(_completedLeadMinutes);
  }

  void _addCurrent() {
    final candidate = _currentCandidate;
    if (candidate == null) return;
    setState(() {
      _selected.add(candidate);
      _includeCurrentCandidate = false;
      if (_presetIndex >= _presetOptions.length && _presetIndex > 0) {
        _presetIndex -= 1;
      }
    });
  }

  void _removeVisibleReminder(int minutes) {
    if (fallbackReminderLeadMinutes.contains(minutes)) return;
    setState(() {
      _selected.remove(minutes);
      if (_currentCandidate == minutes) {
        _includeCurrentCandidate = false;
      }
    });
  }
}

class _SelectedReminderChip extends StatelessWidget {
  const _SelectedReminderChip({
    required this.minutes,
    required this.onRemove,
  });

  final int minutes;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.xs,
        top: AppSpacing.xs,
        bottom: AppSpacing.xs,
      ),
      decoration: ShapeDecoration(
        color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
        shape: AppShapes.smoothRect(AppRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(formatReminderLead(minutes), style: AppTypography.chipText),
          AppIconButton(
            icon: AppIcons.close,
            tooltip: '删除${formatReminderLead(minutes)}',
            size: AppActionSize.sm,
            variant: AppActionVariant.tertiary,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
