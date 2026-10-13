// ignore_for_file: invalid_use_of_protected_member

part of 'edit_task_reminder_picker.dart';

extension _EditTaskReminderPickerBuilders on _EditTaskReminderSheetState {
  double get _pickerContentHeight => _deadlineHasPassed
      ? AppSpacing.xxl + AppSpacing.sm
      : _EditTaskReminderSheetState._pickerHeight;

  double get _modeActionContentHeight =>
      AppTypography.labelBold.fontSize! * AppTypography.labelBold.height! +
      AppSpacing.xs2 * 2;

  double get _sheetHeight {
    final titleHeight =
        AppTypography.titleLarge.fontSize! * AppTypography.titleLarge.height!;
    final helperHeight =
        AppTypography.meta.fontSize! * AppTypography.meta.height!;
    final headerHeight = titleHeight + AppSpacing.xs + helperHeight;
    final modeActionGroupHeight =
        _deadlineHasPassed ? 0.0 : AppSpacing.sm + _modeActionContentHeight;
    return AppSpacing.cardPadding +
        headerHeight +
        AppSpacing.md +
        AppActionTokens.iconBtnSizeSm +
        AppSpacing.md +
        _pickerContentHeight +
        modeActionGroupHeight +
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

  Widget _buildPastDueNotice(BuildContext context) {
    final colors = AppColors.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: [
            Icon(
              AppIcons.info_outline,
              color: colors.primary,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                context.l10n.editTaskReminderPastDueHint,
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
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
      itemExtent: _EditTaskReminderSheetState._pickerItemExtent,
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
            itemExtent: _EditTaskReminderSheetState._pickerItemExtent,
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
            itemExtent: _EditTaskReminderSheetState._pickerItemExtent,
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
}
