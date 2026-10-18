import 'dart:async';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:allflow/shared/widgets/app_date_time_picker.dart';
import 'package:allflow/core/logging/app_log.dart';

import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/active_now_provider.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/tasks/presentation/actions/task_reschedule_undo.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OverdueReviewSheet extends ConsumerStatefulWidget {
  const OverdueReviewSheet({
    super.key,
    required this.initialNow,
    required this.onTaskTap,
    required this.onReschedule,
  });

  final DateTime initialNow;
  final ValueChanged<Task> onTaskTap;
  final Future<void> Function(Task task, DateTime dueAt) onReschedule;

  @override
  ConsumerState<OverdueReviewSheet> createState() => _OverdueReviewSheetState();
}

class _OverdueReviewSheetState extends ConsumerState<OverdueReviewSheet> {
  final _busyTaskIds = <String>{};
  final _selectedTaskIds = <String>{};
  var _reschedulingAll = false;
  var _selectionMode = false;

  List<Task> _overdueTasks(List<Task> tasks, DateTime now) => tasks
      .where((task) => !task.isCompleted && task.dueAt.isBefore(now))
      .toList()
    ..sort((a, b) => a.dueAt.compareTo(b.dueAt));

  Future<void> _rescheduleOne(Task task, DateTime now) async {
    if (_busyTaskIds.contains(task.id) || _reschedulingAll) return;
    setState(() => _busyTaskIds.add(task.id));
    final dueAt = _tomorrowAtTaskTime(task, now);
    try {
      await widget.onReschedule(task, dueAt);
      final movedTasks = _movedTasksAfterReschedule(
        [task],
        {task.id: dueAt},
      );
      if (movedTasks.isNotEmpty && mounted) {
        _showRescheduleFeedback(
          context.l10n.overdueReviewMoveSuccess(movedTasks.length),
          movedTasks,
        );
      }
    } catch (_) {
      _showFailure();
    } finally {
      if (mounted) setState(() => _busyTaskIds.remove(task.id));
    }
  }

  Future<void> _rescheduleAll(List<Task> tasks, DateTime now) async {
    if (_reschedulingAll || tasks.isEmpty) return;
    final targetDueAtByTaskId = {
      for (final task in tasks) task.id: _tomorrowAtTaskTime(task, now),
    };
    setState(() => _reschedulingAll = true);
    try {
      for (final task in tasks) {
        try {
          await widget.onReschedule(
            task,
            targetDueAtByTaskId[task.id]!,
          );
        } catch (_) {
          // Continue so one failure does not leave later overdue tasks untouched.
        }
      }
    } finally {
      if (mounted) setState(() => _reschedulingAll = false);
    }
    if (!mounted) return;

    final movedTasks = _movedTasksAfterReschedule(
      tasks,
      targetDueAtByTaskId,
    );
    final batchTaskIds = tasks.map((task) => task.id).toSet();
    final remainingOverdueCount = _overdueTasks(
      ref.read(todayTasksProvider).value ?? const <Task>[],
      now,
    ).where((task) => batchTaskIds.contains(task.id)).length;
    if (remainingOverdueCount == 0) {
      if (movedTasks.isNotEmpty) {
        _showRescheduleFeedback(
          context.l10n.overdueReviewMoveSuccess(movedTasks.length),
          movedTasks,
        );
      }
      return;
    }
    if (movedTasks.isEmpty) {
      _showFailure();
      return;
    }
    _showRescheduleFeedback(
      context.l10n.overdueReviewMovePartial(
        movedTasks.length,
        remainingOverdueCount,
      ),
      movedTasks,
    );
  }

  DateTime _tomorrowAtTaskTime(Task task, DateTime now) {
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return _atDateWithTaskTime(task, tomorrow);
  }

  DateTime _atDateWithTaskTime(Task task, DateTime date) {
    final localDueAt = task.dueAt.toLocal();
    return DateTime(
      date.year,
      date.month,
      date.day,
      localDueAt.hour,
      localDueAt.minute,
      localDueAt.second,
      localDueAt.millisecond,
      localDueAt.microsecond,
    );
  }

  void _toggleSelectedTask(String taskId) {
    setState(() {
      if (!_selectedTaskIds.add(taskId)) _selectedTaskIds.remove(taskId);
    });
  }

  void _toggleSelectAll(List<Task> tasks) {
    final allSelected = tasks.isNotEmpty &&
        tasks.every((task) => _selectedTaskIds.contains(task.id));
    setState(() {
      if (allSelected) {
        _selectedTaskIds.clear();
      } else {
        _selectedTaskIds
          ..clear()
          ..addAll(tasks.map((task) => task.id));
      }
    });
  }

  void _cancelSelection() {
    setState(() {
      _selectionMode = false;
      _selectedTaskIds.clear();
    });
  }

  Future<void> _chooseDateForSelectedTasks(DateTime now) async {
    if (_reschedulingAll || _selectedTaskIds.isEmpty) return;
    final localNow = now.toLocal();
    final firstDate = DateTime(localNow.year, localNow.month, localNow.day + 1);
    final selectedDate = await showAppDateTimePicker(
      context: context,
      mode: AppDateTimePickerMode.date,
      initial: firstDate,
      minimum: firstDate,
      maximum: DateTime(firstDate.year + 3, firstDate.month, firstDate.day),
      title: context.l10n.taskRescheduleChooseDate,
    );
    if (!mounted || selectedDate == null) return;

    final selectedIds = Set<String>.of(_selectedTaskIds);
    final currentOverdue = _overdueTasks(
      ref.read(todayTasksProvider).value ?? const <Task>[],
      now,
    );
    final selectedTasks = currentOverdue
        .where((task) => selectedIds.contains(task.id))
        .toList(growable: false);
    if (selectedTasks.isEmpty) {
      _cancelSelection();
      return;
    }

    await _rescheduleSelectedTasks(selectedTasks, selectedDate, now);
  }

  Future<void> _rescheduleSelectedTasks(
    List<Task> tasks,
    DateTime targetDate,
    DateTime now,
  ) async {
    if (_reschedulingAll || tasks.isEmpty) return;
    final targetDueAtByTaskId = {
      for (final task in tasks) task.id: _atDateWithTaskTime(task, targetDate),
    };
    final selectedIds = tasks.map((task) => task.id).toSet();
    setState(() => _reschedulingAll = true);
    try {
      for (final task in tasks) {
        try {
          await widget.onReschedule(task, targetDueAtByTaskId[task.id]!);
        } catch (_) {
          // Continue so one failed write does not block the remaining tasks.
        }
      }
    } finally {
      if (mounted) setState(() => _reschedulingAll = false);
    }
    if (!mounted) return;

    final movedTasks = _movedTasksAfterReschedule(
      tasks,
      targetDueAtByTaskId,
    );
    final remainingTasks = _overdueTasks(
      ref.read(todayTasksProvider).value ?? const <Task>[],
      now,
    ).where((task) => selectedIds.contains(task.id));
    final remainingIds = remainingTasks.map((task) => task.id).toSet();
    final remainingCount = remainingIds.length;
    final rescheduledCount = movedTasks.length;
    setState(() {
      _selectedTaskIds
        ..clear()
        ..addAll(remainingIds);
      if (remainingIds.isEmpty) _selectionMode = false;
    });

    if (remainingCount == 0) {
      if (rescheduledCount > 0) {
        _showRescheduleFeedback(
          context.l10n.overdueReviewMoveSuccess(rescheduledCount),
          movedTasks,
        );
      }
      return;
    }
    if (rescheduledCount == 0) {
      _showFailure();
      return;
    }
    _showRescheduleFeedback(
      context.l10n.overdueReviewMovePartial(
        rescheduledCount,
        remainingCount,
      ),
      movedTasks,
    );
  }

  List<TaskRescheduleUndoEntry> _movedTasksAfterReschedule(
    List<Task> originalTasks,
    Map<String, DateTime> targetDueAtByTaskId,
  ) {
    return taskRescheduleUndoEntries(
      originalTasks: originalTasks,
      targetDueAtByTaskId: targetDueAtByTaskId,
      currentTasks: ref.read(todayTasksProvider).valueOrNull ?? const <Task>[],
    );
  }

  void _showRescheduleFeedback(
    String message,
    List<TaskRescheduleUndoEntry> movedTasks,
  ) {
    if (movedTasks.isEmpty) {
      showAppFeedbackSnackBar(context, message);
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    showAppFeedbackSnackBar(
      context,
      message,
      duration: const Duration(seconds: 5),
      action: SnackBarAction(
        label: context.l10n.taskUndo,
        onPressed: () => AppLog.fireAndReport(
          _undoRescheduledTasks(container, movedTasks),
          module: 'inbox',
          operation: 'undo overdue reschedules',
        ),
      ),
    );
  }

  Future<void> _undoRescheduledTasks(
    ProviderContainer container,
    List<TaskRescheduleUndoEntry> movedTasks,
  ) async {
    final result = await undoTaskReschedules(
      entries: movedTasks,
      currentTaskForId: (taskId) =>
          (container.read(todayTasksProvider).valueOrNull ?? const <Task>[])
              .where((task) => task.id == taskId)
              .firstOrNull,
      rescheduleTask: widget.onReschedule,
    );

    if (!mounted) return;
    if (result.failedCount == 0) {
      showAppFeedbackSnackBar(
        context,
        context.l10n.taskRescheduleUndoSuccess(result.restoredCount),
      );
    } else if (result.restoredCount == 0) {
      showAppFeedbackSnackBar(
        context,
        context.l10n.taskRescheduleUndoFailed,
      );
    } else {
      showAppFeedbackSnackBar(
        context,
        context.l10n.taskRescheduleUndoPartial(
          result.restoredCount,
          result.failedCount,
        ),
      );
    }
  }

  void _showFailure() {
    showAppFeedbackSnackBar(context, context.l10n.overdueReviewMoveFailed);
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(todayTasksProvider).value ?? const <Task>[];
    final now = ref.watch(activeNowProvider).value ?? widget.initialNow;
    final overdue = _overdueTasks(tasks, now);
    final colors = AppColors.of(context);
    final selectedCount =
        overdue.where((task) => _selectedTaskIds.contains(task.id)).length;
    final allSelected = overdue.isNotEmpty && selectedCount == overdue.length;
    final isBusy = _reschedulingAll || _busyTaskIds.isNotEmpty;
    final l10n = context.l10n;
    final headerActions = _selectionMode
        ? <Widget>[
            AppButton(
              onPressed: isBusy ? null : () => _toggleSelectAll(overdue),
              label: allSelected
                  ? l10n.overdueReviewDeselectAll
                  : l10n.overdueReviewSelectAll,
              size: AppActionSize.sm,
              variant: AppActionVariant.secondary,
              expand: false,
              backgroundColor: colors.surfaceRaised,
            ),
            AppButton(
              onPressed: isBusy ? null : _cancelSelection,
              label: l10n.commonCancel,
              size: AppActionSize.sm,
              variant: AppActionVariant.secondary,
              expand: false,
              backgroundColor: colors.surfaceRaised,
            ),
          ]
        : <Widget>[
            AppButton(
              onPressed:
                  isBusy ? null : () => setState(() => _selectionMode = true),
              label: l10n.overdueReviewSelectToReschedule,
              leading: Icon(AppIcons.calendar_month_outlined, size: 17),
              size: AppActionSize.sm,
              variant: AppActionVariant.secondary,
              expand: false,
              backgroundColor: colors.surfaceRaised,
            ),
            AppButton(
              onPressed: isBusy ? null : () => _rescheduleAll(overdue, now),
              label: _reschedulingAll
                  ? l10n.overdueReviewProcessing
                  : l10n.overdueReviewAllTomorrow,
              leading: _reschedulingAll
                  ? const CupertinoActivityIndicator(radius: 7.5)
                  : Icon(AppIcons.calendar_today_outlined, size: 17),
              size: AppActionSize.sm,
              expand: false,
            ),
          ];

    return AppBottomSheetScaffold(
      height: MediaQuery.sizeOf(context).height * 0.52,
      backgroundColor: colors.surface,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final title = Text(
                  l10n.inboxOverdueReview,
                  style: AppTypography.titleLarge.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                );
                if (constraints.maxWidth < 480) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title,
                      if (overdue.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var index = 0;
                                index < headerActions.length;
                                index++) ...[
                              if (index > 0)
                                const SizedBox(width: AppSpacing.xs),
                              Expanded(child: headerActions[index]),
                            ],
                          ],
                        ),
                      ],
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: title),
                    if (overdue.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          headerActions[0],
                          const SizedBox(width: AppSpacing.xs),
                          headerActions[1],
                        ],
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            if (overdue.isNotEmpty)
              Text(
                _selectionMode
                    ? l10n.overdueReviewSelectedCount(selectedCount)
                    : l10n.overdueReviewPendingHint(overdue.length),
                style: AppTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            if (overdue.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  _selectionMode
                      ? l10n.overdueReviewSelectionHint
                      : l10n.overdueReviewReminderHint,
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            if (_selectionMode && overdue.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                key: const ValueKey('overdue-move-selected-button'),
                onPressed: selectedCount == 0 || isBusy
                    ? null
                    : () => _chooseDateForSelectedTasks(now),
                label: l10n.overdueReviewMoveSelected(selectedCount),
                leading: Icon(AppIcons.calendar_month_outlined),
                size: AppActionSize.lg,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: overdue.isEmpty
                  ? Center(
                      child: Text(
                        l10n.overdueReviewNoTasks,
                        style: AppTypography.bodyMedium.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    )
                  : CustomScrollView(
                      primary: false,
                      slivers: [
                        DecoratedSliver(
                          decoration: ShapeDecoration(
                            color: colors.surfaceRaised,
                            shape: AppShapes.smoothRect(
                              InboxPageTokens.groupRadius,
                            ),
                          ),
                          sliver: SliverList.builder(
                            itemCount: overdue.length,
                            itemBuilder: (context, index) => Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _OverdueTaskRow(
                                  task: overdue[index],
                                  now: now,
                                  busy: _reschedulingAll ||
                                      _busyTaskIds.contains(overdue[index].id),
                                  selecting: _selectionMode,
                                  selected: _selectedTaskIds
                                      .contains(overdue[index].id),
                                  onTap: () => widget.onTaskTap(overdue[index]),
                                  onToggleSelected: () =>
                                      _toggleSelectedTask(overdue[index].id),
                                  onReschedule: () =>
                                      _rescheduleOne(overdue[index], now),
                                ),
                                if (index < overdue.length - 1)
                                  Divider(
                                    height: 1,
                                    indent: AppSpacing.md,
                                    color: colors.borderSubtle,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverdueTaskRow extends StatelessWidget {
  const _OverdueTaskRow({
    required this.task,
    required this.now,
    required this.busy,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onToggleSelected,
    required this.onReschedule,
  });

  final Task task;
  final DateTime now;
  final bool busy;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onToggleSelected;
  final VoidCallback onReschedule;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.sm,
      ),
      child: Row(
        children: [
          if (selecting)
            AppPressableSurface(
              key: ValueKey('overdue-selection-${task.id}'),
              onPressed: busy ? null : onToggleSelected,
              semanticLabel: l10n.overdueReviewSelectTask(task.title),
              selected: selected,
              customBorder: const CircleBorder(),
              constraints: const BoxConstraints.tightFor(
                width: InboxTaskRowTokens.checkboxTapTargetSize,
                height: InboxTaskRowTokens.checkboxTapTargetSize,
              ),
              child: InboxTaskCheckbox(
                checked: selected,
                borderColor: selected ? colors.primary : AppColors.borderStrong,
                checkColor: Colors.white,
                fillColor: selected ? colors.primary : null,
              ),
            ),
          Expanded(
            child: AppPressableSurface(
              onPressed: busy
                  ? null
                  : selecting
                      ? onToggleSelected
                      : onTap,
              semanticLabel: selecting
                  ? l10n.overdueReviewSelectTask(task.title)
                  : '编辑${task.title}',
              customBorder: AppShapes.smoothRect(10),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    formatTaskListTime(task.dueAt, now: now),
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.error,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!selecting) ...[
            const SizedBox(width: AppSpacing.xs),
            AppButton(
              onPressed: busy ? null : onReschedule,
              label: busy
                  ? l10n.overdueReviewProcessing
                  : l10n.overdueReviewTomorrow,
              size: AppActionSize.sm,
              variant: AppActionVariant.secondary,
              expand: false,
            ),
          ],
        ],
      ),
    );
  }
}
