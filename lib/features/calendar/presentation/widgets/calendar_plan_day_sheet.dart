import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalendarPlanDayResult {
  const CalendarPlanDayResult({
    this.createTask = false,
    this.scheduledCount = 0,
  });

  final bool createTask;
  final int scheduledCount;
}

class CalendarPlanDaySheet extends StatefulWidget {
  const CalendarPlanDaySheet({
    super.key,
    required this.date,
    required this.now,
    required this.tasks,
    required this.onScheduleTask,
    this.canCreateTask = false,
  });

  final DateTime date;
  final DateTime now;
  final List<Task> tasks;
  final Future<bool> Function(Task task) onScheduleTask;
  final bool canCreateTask;

  @override
  State<CalendarPlanDaySheet> createState() => _CalendarPlanDaySheetState();
}

class _CalendarPlanDaySheetState extends State<CalendarPlanDaySheet> {
  late final List<Task> _tasks;
  final Set<String> _selectedIds = {};
  var _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _tasks = List<Task>.of(widget.tasks)
      ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
  }

  Future<void> _saveSelected() async {
    if (_saving || _selectedIds.isEmpty) return;
    final selectedTasks = [
      for (final task in _tasks)
        if (_selectedIds.contains(task.id)) task,
    ];
    setState(() {
      _saving = true;
      _saveError = null;
    });

    final scheduledIds = <String>{};
    for (final task in selectedTasks) {
      try {
        if (await widget.onScheduleTask(task)) scheduledIds.add(task.id);
      } catch (_) {
        // Keep failed tasks selected so the user can retry them.
      }
    }
    if (!mounted) return;

    if (scheduledIds.length == selectedTasks.length) {
      Navigator.of(context).pop(
        CalendarPlanDayResult(scheduledCount: scheduledIds.length),
      );
      return;
    }

    setState(() {
      _tasks.removeWhere((task) => scheduledIds.contains(task.id));
      _selectedIds.removeAll(scheduledIds);
      _saveError = context.l10n.calendarPlanPartialFailure(
        scheduledIds.length,
        selectedTasks.length - scheduledIds.length,
      );
      _saving = false;
    });
  }

  void _createTask() {
    if (_saving || !widget.canCreateTask) return;
    Navigator.of(context).pop(const CalendarPlanDayResult(createTask: true));
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final dateLabel = DateFormat.MMMEd(localeTag).format(widget.date);

    return AppBottomSheetScaffold(
      height: MediaQuery.sizeOf(context).height * 0.76,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.sm,
          AppSpacing.pageHorizontal,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.calendarPlanTitle(dateLabel),
              style: AppTypography.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.calendarPlanHint,
              style: AppTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: _tasks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppIcons.calendar_month_outlined,
                            size: AppSpacing.xxl,
                            color: colors.textTertiary,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.calendarPlanNoCandidates,
                            style: AppTypography.bodyMedium.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.calendarScheduleTaskHint,
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall.copyWith(
                              color: colors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : CustomScrollView(
                      primary: false,
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.zero,
                          sliver: SliverList.builder(
                            itemCount: _tasks.length,
                            itemBuilder: (context, index) {
                              final task = _tasks[index];
                              final selected = _selectedIds.contains(task.id);
                              final originalDate = DateFormat.MMMd(localeTag)
                                  .add_Hm()
                                  .format(task.dueAt.toLocal());
                              return _CalendarPlanTaskRow(
                                task: task,
                                selected: selected,
                                originalDate: originalDate,
                                isOverdue: task.dueAt.isBefore(widget.now),
                                enabled: !_saving,
                                onTap: () {
                                  setState(() {
                                    _saveError = null;
                                    if (selected) {
                                      _selectedIds.remove(task.id);
                                    } else {
                                      _selectedIds.add(task.id);
                                    }
                                  });
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
            if (_saveError != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Semantics(
                liveRegion: true,
                child: Text(
                  _saveError!,
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.error,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (widget.canCreateTask) ...[
                  AppButton(
                    label: l10n.calendarPlanNewTask,
                    variant: AppActionVariant.tertiary,
                    size: AppActionSize.md,
                    expand: false,
                    onPressed: _saving ? null : _createTask,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Expanded(
                  child: AppButton(
                    label: _selectedIds.isEmpty
                        ? l10n.calendarPlanChooseTasks
                        : l10n.calendarPlanSaveSelected(_selectedIds.length),
                    onPressed:
                        _saving || _selectedIds.isEmpty ? null : _saveSelected,
                    loading: _saving,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarPlanTaskRow extends StatelessWidget {
  const _CalendarPlanTaskRow({
    required this.task,
    required this.selected,
    required this.originalDate,
    required this.isOverdue,
    required this.enabled,
    required this.onTap,
  });

  final Task task;
  final bool selected;
  final String originalDate;
  final bool isOverdue;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    return AppPressableSurface(
      onPressed: enabled ? onTap : null,
      semanticLabel:
          '${task.title}, ${l10n.calendarPlanOriginalDue(originalDate)}',
      customBorder: AppShapes.smoothRect(AppRadius.md),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(
            selected ? AppIcons.check_circle_outline : AppIcons.add,
            size: 22,
            color: selected ? colors.primary : colors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs2),
                Text(
                  isOverdue
                      ? '${l10n.todayOverdue} · ${l10n.calendarPlanOriginalDue(originalDate)}'
                      : l10n.calendarPlanOriginalDue(originalDate),
                  style: AppTypography.caption.copyWith(
                    color: isOverdue ? colors.error : colors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
