import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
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
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Future<List<int>?> showEditTaskReminderPicker({
  required BuildContext context,
  required DateTime dueAt,
  required Iterable<int> initialLeadMinutes,
}) {
  return showModalBottomSheet<List<int>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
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
  static const double _pickerHeight = 168;
  static const double _pickerItemExtent = 44;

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

  @override
  void initState() {
    super.initState();
    _openedAt = DateTime.now();
    _selected =
        normalizeTaskReminderLeadMinutes(widget.initialLeadMinutes).toSet();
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetColor =
        isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;
    return SafeArea(
      top: false,
      child: Container(
        key: _EditTaskReminderSheet.sheetKey,
        height: _sheetHeight,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.cardPadding,
          AppSpacing.cardPadding,
          AppSpacing.cardPadding,
          AppSpacing.lg,
        ),
        decoration: ShapeDecoration(
          color: sheetColor,
          shape: AppShapes.smoothRect(AppRadius.sheet),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: AppSpacing.md),
            _buildSelectedReminders(context),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: _pickerHeight,
              child: _mode == _ReminderPickerMode.preset
                  ? _buildPresetPicker(context)
                  : _buildCustomPickers(context),
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildModeAction(context),
            const Spacer(),
            Row(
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
                    onPressed: () {
                      Navigator.of(context).pop(
                        _completedLeadMinutes,
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double get _sheetHeight {
    final titleHeight =
        AppTypography.titleLarge.fontSize! * AppTypography.titleLarge.height!;
    final helperHeight =
        AppTypography.meta.fontSize! * AppTypography.meta.height!;
    final headerHeight = titleHeight + AppSpacing.xs + helperHeight;
    final modeActionHeight =
        AppTypography.labelBold.fontSize! * AppTypography.labelBold.height! +
            AppSpacing.xs2 * 2;

    return AppSpacing.cardPadding +
        headerHeight +
        AppSpacing.md +
        AppActionTokens.iconBtnSizeSm +
        AppSpacing.md +
        _pickerHeight +
        AppSpacing.sm +
        modeActionHeight +
        AppSpacing.md +
        AppActionTokens.buttonHeight(AppActionSize.sm) +
        AppSpacing.lg;
  }

  Widget _buildModeAction(BuildContext context) {
    final canReturnToPreset = _presetOptions.isNotEmpty;
    if (_mode == _ReminderPickerMode.custom && !canReturnToPreset) {
      return const SizedBox(height: AppSpacing.xl);
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? AppColors.darkPrimary : AppColors.primary;
    final isPreset = _mode == _ReminderPickerMode.preset;
    return Center(
      child: AppPressableSurface(
        onPressed: () => setState(() {
          _mode = isPreset
              ? _ReminderPickerMode.custom
              : _ReminderPickerMode.preset;
        }),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs2,
        ),
        child: Text(
          isPreset ? '自定义...' : '返回预设',
          style: AppTypography.labelBold.copyWith(color: color),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final helperColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('提醒', style: AppTypography.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '选择这个任务自己的提醒时间。',
          style: AppTypography.meta.copyWith(color: helperColor),
        ),
      ],
    );
  }

  Widget _buildSelectedReminders(BuildContext context) {
    final selected = _visibleLeadMinutes;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final emptyColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;
    if (selected.isEmpty) {
      return Text(
        '未添加提醒',
        style: AppTypography.meta.copyWith(color: emptyColor),
      );
    }
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final minutes in selected)
          _SelectedReminderChip(
            minutes: minutes,
            onRemove: () => _removeVisibleReminder(minutes),
          ),
      ],
    );
  }

  Widget _buildPresetPicker(BuildContext context) {
    final options = _presetOptions;
    if (options.isEmpty) {
      return const Center(child: Text('没有可添加的预设'));
    }
    final effectiveIndex = _presetIndex.clamp(0, options.length - 1);
    if (effectiveIndex != _presetIndex) {
      _presetIndex = effectiveIndex;
      _presetController =
          FixedExtentScrollController(initialItem: _presetIndex);
    }
    return CupertinoPicker(
      scrollController: _presetController,
      itemExtent: _pickerItemExtent,
      selectionOverlay: const CupertinoPickerDefaultSelectionOverlay(),
      onSelectedItemChanged: (index) {
        setState(() {
          _presetIndex = index;
          _includeCurrentCandidate = true;
        });
      },
      children: [
        for (final minutes in options)
          Center(
            child: Text(
              formatTaskReminderPresetLabel(minutes),
              style: AppTypography.titleMedium,
            ),
          ),
      ],
    );
  }

  Widget _buildCustomPickers(BuildContext context) {
    final values = taskReminderCustomValuesForUnit(_customUnit);
    if (_customValueIndex >= values.length) {
      _customValueIndex = values.length - 1;
      _customValueController =
          FixedExtentScrollController(initialItem: _customValueIndex);
    }
    return Row(
      children: [
        Expanded(
          child: CupertinoPicker(
            scrollController: _customValueController,
            itemExtent: _pickerItemExtent,
            selectionOverlay: const CupertinoPickerDefaultSelectionOverlay(),
            onSelectedItemChanged: (index) {
              setState(() {
                _customValueIndex = index;
                _includeCurrentCandidate = true;
              });
            },
            children: [
              for (final value in values)
                Center(
                  child: Text('$value', style: AppTypography.titleMedium),
                ),
            ],
          ),
        ),
        Expanded(
          child: CupertinoPicker(
            scrollController: _customUnitController,
            itemExtent: _pickerItemExtent,
            selectionOverlay: const CupertinoPickerDefaultSelectionOverlay(),
            onSelectedItemChanged: (index) {
              final nextUnit = TaskReminderCustomUnit.values[index];
              setState(() {
                _customUnit = nextUnit;
                _customValueIndex = 0;
                _includeCurrentCandidate = true;
                _customValueController =
                    FixedExtentScrollController(initialItem: 0);
              });
            },
            children: [
              for (final unit in TaskReminderCustomUnit.values)
                Center(
                  child: Text(
                    formatTaskReminderCustomUnit(unit),
                    style: AppTypography.titleMedium,
                  ),
                ),
            ],
          ),
        ),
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
