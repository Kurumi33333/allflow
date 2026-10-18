import 'dart:async';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/providers/active_now_provider.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_grid.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_date_math.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_day_agenda_sheet.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_day_timeline.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_plan_day_sheet.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_task_list_section.dart';
import 'package:allflow/features/calendar/presentation/providers/calendar_tasks_provider.dart';
import 'package:allflow/features/calendar/presentation/models/calendar_schedule_entry.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/actions/task_space_actions.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/features/tasks/presentation/actions/task_reschedule_undo.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_reschedule_sheet.dart';
import 'package:allflow/features/tasks/presentation/providers/task_category_analysis_provider.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_category_filter_chips.dart';
import 'package:allflow/features/tasks/utils/task_search.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_task_edit_page.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_inline_header_search.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_skeleton.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:allflow/shared/utils/search_text_matcher.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({
    super.key,
    this.focusDate,
    this.focusDateRequest = 0,
    this.onCreateTaskAt,
  });

  final DateTime? focusDate;
  final int focusDateRequest;
  final ValueChanged<DateTime>? onCreateTaskAt;

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  static const _completionSnackBarDuration = Duration(seconds: 3);

  final _completingTaskIds = <String>{};
  late DateTime _selectedDate;
  late DateTime _visibleMonth;
  var _isCalendarExpanded = true;
  var _searchQuery = '';
  var _selectedCategoryKey = TaskCategoryPresets.allKey;

  @override
  void initState() {
    super.initState();
    final today = _normalizeDate(widget.focusDate ?? DateTime.now());
    _selectedDate = today;
    _visibleMonth = DateTime(today.year, today.month);
    _isCalendarExpanded = widget.focusDate == null;
  }

  @override
  void didUpdateWidget(covariant CalendarPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusDate == null ||
        oldWidget.focusDateRequest == widget.focusDateRequest) {
      return;
    }
    final focusDate = _normalizeDate(widget.focusDate!);
    _selectedDate = focusDate;
    _visibleMonth = _monthStart(focusDate);
    _isCalendarExpanded = false;
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime _monthStart(DateTime date) {
    return DateTime(date.year, date.month);
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = _normalizeDate(date);
      _visibleMonth = _monthStart(date);
      _isCalendarExpanded = false;
    });
  }

  /// Points the calendar query at the visible month and the active search.
  void _syncTaskWindow() {
    final window = calendarTaskWindowFor(_selectedDate, _searchQuery.trim());
    if (ref.read(calendarTaskWindowProvider) == window) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(calendarTaskWindowProvider.notifier).state =
          calendarTaskWindowFor(_selectedDate, _searchQuery.trim());
    });
  }

  void _createTaskAtDate(DateTime date) {
    widget.onCreateTaskAt?.call(
      DateTime(date.year, date.month, date.day, 23, 59),
    );
  }

  void _changeMonth(DateTime month) {
    final nextMonth = _monthStart(month);
    setState(() {
      _visibleMonth = nextMonth;
      final lastDay = DateTime(nextMonth.year, nextMonth.month + 1, 0).day;
      final nextDay = _selectedDate.day;
      _selectedDate = DateTime(
        nextMonth.year,
        nextMonth.month,
        nextDay > lastDay ? lastDay : nextDay,
      );
    });
  }

  void _selectToday(DateTime now) {
    _selectDate(_normalizeDate(now));
  }

  String _localeTag(BuildContext context) {
    return Localizations.localeOf(context).toLanguageTag();
  }

  String _dayHeader(BuildContext context) {
    return DateFormat.MMMMd(_localeTag(context))
        .add_EEEE()
        .format(_selectedDate);
  }

  void _openTask(Task task) {
    Navigator.of(context).push(
      appSecondaryPageRoute(builder: (_) => EditTaskPage(task: task)),
    );
  }

  Future<void> _openSharedTask(SharedTask task) async {
    List<Space> spaces;
    try {
      spaces = ref.read(spacesProvider).valueOrNull ??
          await ref.read(spacesProvider.future);
    } catch (error, stackTrace) {
      AppLog.error(
          'calendar', 'load shared task space failed', error, stackTrace);
      if (mounted) {
        showAppFeedbackSnackBar(context, context.l10n.authUnknownError);
      }
      return;
    }
    if (!mounted) return;
    Space? space;
    for (final candidate in spaces) {
      if (candidate.id == task.spaceId) {
        space = candidate;
        break;
      }
    }
    if (space == null) {
      showAppFeedbackSnackBar(context, context.l10n.authUnknownError);
      return;
    }
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (_) => SharedTaskEditPage(
          space: space!,
          initialSharedTask: task,
        ),
      ),
    );
  }

  void _toggleTaskComplete(Task task, Offset _) {
    if (task.isCompleted) {
      AppLog.fireAndReport(
        ref.read(taskActionsProvider.notifier).setComplete(task, false),
        module: 'calendar',
        operation: 'toggle task complete failed',
      );
      return;
    }
    if (!_completingTaskIds.add(task.id)) return;
    AppLog.fireAndReport(
      _completeAfterCheckAnimation(task),
      module: 'calendar',
      operation: 'toggle task complete failed',
    );
  }

  /// Lets the row play its check animation before the task leaves the
  /// pending list, then offers an undo.
  Future<void> _completeAfterCheckAnimation(Task task) async {
    final actions = ref.read(taskActionsProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await Future<void>.delayed(AppMotion.checkComplete);
      await actions.setComplete(task, true);
    } finally {
      _completingTaskIds.remove(task.id);
    }
    if (!mounted) return;
    showAppFeedbackSnackBarOn(
      messenger,
      l10n.taskCompletedMessage(task.title),
      duration: _completionSnackBarDuration,
      action: SnackBarAction(
        label: l10n.taskUndo,
        onPressed: () => AppLog.fireAndReport(
          actions.setComplete(task, false),
          module: 'calendar',
          operation: 'undo task complete failed',
        ),
      ),
    );
  }

  Future<void> _handleChecklistItemToggle(
    Task task,
    String itemId,
  ) async {
    try {
      await ref.read(taskActionsProvider.notifier).toggleChecklistItem(
            task: task,
            itemId: itemId,
          );
    } catch (error, stackTrace) {
      AppLog.error('task', 'toggle checklist item failed', error, stackTrace);
      if (mounted) {
        showAppFeedbackSnackBar(context, context.l10n.authUnknownError);
      }
    }
  }

  Future<void> _handleSendToSpace(Task task) =>
      sendTaskToSpace(context: context, ref: ref, task: task);

  Future<void> _handleDeleteTap(Task task) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: l10n.editTaskDeleteTitle,
      message: l10n.editTaskDeleteConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(taskActionsProvider.notifier).deleteTask(task.id);
  }

  Future<void> _openPlanDaySheet({
    required DateTime date,
    required List<Task> tasks,
    required DateTime now,
  }) async {
    final selectedDay = _normalizeDate(date);
    final container = ProviderScope.containerOf(context, listen: false);
    final candidates = tasks
        .where(
          (task) =>
              !task.isCompleted &&
              !isSameDay(task.dueAt.toLocal(), selectedDay),
        )
        .toList()
      ..sort((a, b) {
        final aOverdue = a.dueAt.isBefore(now);
        final bOverdue = b.dueAt.isBefore(now);
        if (aOverdue != bOverdue) return aOverdue ? -1 : 1;
        if (a.isImportant != b.isImportant) return a.isImportant ? -1 : 1;
        return a.dueAt.compareTo(b.dueAt);
      });
    final targetDueAtByTaskId = <String, DateTime>{};

    final result = await showAppBottomSheet<CalendarPlanDayResult>(
      context: context,
      builder: (_) => CalendarPlanDaySheet(
        date: selectedDay,
        now: now,
        tasks: candidates,
        onScheduleTask: (task) async {
          final localDueAt = task.dueAt.toLocal();
          final dueAt = DateTime(
            selectedDay.year,
            selectedDay.month,
            selectedDay.day,
            localDueAt.hour,
            localDueAt.minute,
            localDueAt.second,
            localDueAt.millisecond,
            localDueAt.microsecond,
          );
          try {
            await container
                .read(taskActionsProvider.notifier)
                .rescheduleTask(task, dueAt);
          } catch (error, stackTrace) {
            AppLog.error(
              'calendar',
              'schedule task on selected day failed',
              error,
              stackTrace,
            );
          }
          final currentTask = _taskForId(container, task.id);
          if (currentTask == null ||
              currentTask.isCompleted ||
              currentTask.dueAt != dueAt) {
            return false;
          }
          targetDueAtByTaskId[task.id] = dueAt;
          return true;
        },
        canCreateTask: widget.onCreateTaskAt != null,
      ),
    );
    if (!mounted) return;
    if (result?.createTask ?? false) {
      _createTaskAtDate(selectedDay);
      return;
    }

    final movedTasks = taskRescheduleUndoEntries(
      originalTasks: candidates,
      targetDueAtByTaskId: targetDueAtByTaskId,
      currentTasks:
          container.read(todayTasksProvider).valueOrNull ?? const <Task>[],
    );
    if (movedTasks.isNotEmpty) {
      _showPlanDayRescheduleFeedback(container, movedTasks);
    } else if ((result?.scheduledCount ?? 0) > 0) {
      showAppFeedbackSnackBar(
        context,
        context.l10n.calendarPlanSaved(result!.scheduledCount),
      );
    }
  }

  void _showPlanDayRescheduleFeedback(
    ProviderContainer container,
    List<TaskRescheduleUndoEntry> movedTasks,
  ) {
    showAppFeedbackSnackBar(
      context,
      context.l10n.calendarPlanSaved(movedTasks.length),
      duration: const Duration(seconds: 5),
      action: SnackBarAction(
        label: context.l10n.taskUndo,
        onPressed: () => AppLog.fireAndReport(
          _undoPlanDayReschedules(container, movedTasks),
          module: 'calendar',
          operation: 'undo plan day reschedules',
        ),
      ),
    );
  }

  Future<void> _undoPlanDayReschedules(
    ProviderContainer container,
    List<TaskRescheduleUndoEntry> movedTasks,
  ) async {
    final result = await undoTaskReschedules(
      entries: movedTasks,
      currentTaskForId: (taskId) => _taskForId(container, taskId),
      rescheduleTask: (task, dueAt) => container
          .read(taskActionsProvider.notifier)
          .rescheduleTask(task, dueAt),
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

  Task? _taskForId(ProviderContainer container, String taskId) {
    return (container.read(todayTasksProvider).valueOrNull ?? const <Task>[])
        .where((task) => task.id == taskId)
        .firstOrNull;
  }

  Future<void> _openDayAgenda({
    required DateTime date,
    required List<Task> tasks,
    required List<SharedTask> sharedTasks,
    required DateTime now,
  }) async {
    final result = await showAppBottomSheet<CalendarDayAgendaResult>(
      context: context,
      builder: (_) => CalendarDayAgendaSheet(
        date: date,
        now: now,
        tasks: tasks,
        sharedTasks: sharedTasks,
        canCreateTask: widget.onCreateTaskAt != null,
      ),
    );
    if (!mounted || result == null) return;
    if (result.task != null) {
      _openTask(result.task!);
    } else if (result.sharedTask != null) {
      _openSharedTask(result.sharedTask!);
    } else if (result.createAt != null) {
      widget.onCreateTaskAt?.call(result.createAt!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = ref.watch(activeNowProvider).value ?? DateTime.now();
    final categoryAnalyzingTaskIds = ref.watch(taskCategoryAnalysisProvider);
    _syncTaskWindow();
    final calendarDataAsync =
        ref.watch(calendarPageDataProvider(_selectedDate));
    final viewportWidth = AppPageLayoutTokens.contentWidth(
      MediaQuery.sizeOf(context).width,
    );
    final minimumCalendarGridWidth =
        calendarDaysPerWeek * AppActionTokens.iconBtnSizeMd;
    const calendarGridPadding = AppSpacing.sm;
    final calendarGridWidth =
        viewportWidth - (AppSpacing.pageHorizontal + calendarGridPadding) * 2;
    final calendarGridHorizontalSpacing =
        ((calendarGridWidth - minimumCalendarGridWidth) /
                (calendarDaysPerWeek - 1))
            .clamp(0.0, AppSpacing.xs)
            .toDouble();
    final bottomInset = AppPageLayoutTokens.bottomInset(context);
    final colors = AppColors.of(context);

    final slivers = calendarDataAsync.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      data: (data) {
        final normalizedQuery = _searchQuery.trim();
        final isSearching = normalizedQuery.isNotEmpty;
        final hasCategoryFilter =
            _selectedCategoryKey != TaskCategoryPresets.allKey;
        final categorySource = isSearching ? data.tasks : data.selectedTasks;
        final categoryFilteredTasks = filterTasksByCategory(
          categorySource,
          _selectedCategoryKey,
        );
        final filteredTasks = isSearching
            ? searchTasks(categoryFilteredTasks, normalizedQuery)
            : categoryFilteredTasks;
        final sharedTaskSource =
            isSearching ? data.sharedTasks : data.selectedSharedTasks;
        final filteredSharedTasks = hasCategoryFilter
            ? const <SharedTask>[]
            : sharedTaskSource
                .where(
                  (task) =>
                      !isSearching ||
                      _sharedTaskMatchesSearch(task, normalizedQuery),
                )
                .toList(growable: false);
        final calendarEntries = <CalendarScheduleEntry>[
          for (final task in filteredTasks)
            CalendarScheduleEntry.personal(task),
          for (final task in filteredSharedTasks)
            CalendarScheduleEntry.shared(task),
        ]..sort((a, b) => a.dueAt.compareTo(b.dueAt));
        final hasCalendarEntries = calendarEntries.isNotEmpty;
        final hasTasksToPlan = !isSearching &&
            data.tasks.any(
              (task) =>
                  !task.isCompleted &&
                  !isSameDay(task.dueAt.toLocal(), _selectedDate),
            );
        final canPlanDay =
            !isSearching && data.selectedTasks.isEmpty && hasTasksToPlan;
        final canCreateTaskForDate =
            !isSearching && widget.onCreateTaskAt != null;
        final showDateAction = (hasCalendarEntries || canPlanDay) &&
            (hasTasksToPlan || canCreateTaskForDate);
        final showEmptyCreateAction = !hasCalendarEntries &&
            !isSearching &&
            !hasCategoryFilter &&
            !canPlanDay &&
            widget.onCreateTaskAt != null;
        final showEmptyPlanAction = !hasCalendarEntries &&
            !isSearching &&
            !hasCategoryFilter &&
            canPlanDay;
        return <Widget>[
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  CalendarMonthGrid(
                    visibleMonth: _visibleMonth,
                    selectedDate: _selectedDate,
                    today: _normalizeDate(now),
                    localeTag: _localeTag(context),
                    taskCounts: data.taskCounts,
                    dayMarkers: data.dayMarkers,
                    isExpanded: _isCalendarExpanded,
                    gridHorizontalPadding: calendarGridPadding,
                    headerHorizontalPadding: AppSpacing.xs2,
                    horizontalSpacing: calendarGridHorizontalSpacing,
                    onSelectDate: _selectDate,
                    onMonthChanged: _changeMonth,
                    onSelectToday: () => _selectToday(now),
                    onToggleExpanded: () => setState(
                      () => _isCalendarExpanded = !_isCalendarExpanded,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.blockGap),
                  TaskCategoryFilterChips(
                    canvasColor: InboxPageTokens.canvas(context),
                    chipColor: InboxPageTokens.secondaryFill(context),
                    selectedKey: _selectedCategoryKey,
                    onChanged: (value) =>
                        setState(() => _selectedCategoryKey = value),
                  ),
                  const SizedBox(height: AppSpacing.blockGap),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs2,
                    ),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            isSearching
                                ? l10n.commonSearch
                                : _dayHeader(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleMedium.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          l10n.calendarTaskCount(calendarEntries.length),
                          style: AppTypography.bodyMedium.copyWith(
                            color: colors.textTertiary,
                          ),
                        ),
                        const Spacer(),
                        if (showDateAction)
                          AppIconButton(
                            key: ValueKey(
                              hasTasksToPlan
                                  ? 'calendar-plan-day-button'
                                  : 'calendar-create-task-button',
                            ),
                            icon: hasTasksToPlan
                                ? AppIcons.calendar_month_outlined
                                : AppIcons.plus,
                            tooltip: hasTasksToPlan
                                ? l10n.calendarPlanScheduleAction
                                : l10n.calendarPlanNewTask,
                            semanticLabel: hasTasksToPlan
                                ? l10n.calendarPlanScheduleAction
                                : l10n.calendarPlanNewTask,
                            onPressed: hasTasksToPlan
                                ? () => _openPlanDaySheet(
                                      date: _selectedDate,
                                      tasks: data.tasks,
                                      now: now,
                                    )
                                : () => _createTaskAtDate(_selectedDate),
                            variant: AppActionVariant.tertiary,
                            size: AppActionSize.sm,
                            shadowEnabled: false,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (!isSearching &&
                      (hasCalendarEntries ||
                          widget.onCreateTaskAt != null)) ...[
                    CalendarDayTimeline(
                      tasks: filteredTasks,
                      sharedTasks: filteredSharedTasks,
                      now: now,
                      selectedDate: _selectedDate,
                      showTrack: hasCalendarEntries,
                      onOpenAgenda: () => _openDayAgenda(
                        date: _selectedDate,
                        tasks: filteredTasks,
                        sharedTasks: filteredSharedTasks,
                        now: now,
                      ),
                    ),
                    if (hasCalendarEntries)
                      const SizedBox(height: AppSpacing.blockGap),
                  ],
                ],
              ),
            ),
          ),
          if (!hasCalendarEntries)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.none,
                AppSpacing.pageHorizontal,
                bottomInset + AppSpacing.xl,
              ),
              sliver: SliverToBoxAdapter(
                child: AppEmptyState(
                  icon: AppIcons.event_busy_outlined,
                  message: l10n.calendarNoTasks,
                  supportingText: canPlanDay
                      ? l10n.calendarPlanEmptyHint
                      : showEmptyCreateAction
                          ? l10n.calendarScheduleTaskHint
                          : null,
                  actionLabel: showEmptyPlanAction
                      ? l10n.calendarPlanScheduleAction
                      : showEmptyCreateAction
                          ? l10n.calendarPlanNewTask
                          : null,
                  onAction: showEmptyPlanAction
                      ? () => _openPlanDaySheet(
                            date: _selectedDate,
                            tasks: data.tasks,
                            now: now,
                          )
                      : showEmptyCreateAction
                          ? () => _createTaskAtDate(_selectedDate)
                          : null,
                  variant: AppEmptyStateVariant.quiet,
                ),
              ),
            )
          else
            CalendarTaskListSliver(
              tasks: filteredTasks,
              sharedTasks: filteredSharedTasks,
              now: now,
              onTaskTap: _openTask,
              onTaskCompleteTap: _toggleTaskComplete,
              onChecklistItemToggle: _handleChecklistItemToggle,
              onTaskDelete: _handleDeleteTap,
              onTaskSendToSpace: _handleSendToSpace,
              onTaskReschedule: (task) => rescheduleTaskWithPicker(
                context: context,
                ref: ref,
                task: task,
                now: now,
              ),
              onSharedTaskTap: _openSharedTask,
              categoryAnalyzingTaskIds: categoryAnalyzingTaskIds,
              horizontalInset: AppSpacing.pageHorizontal,
              bottomPadding: bottomInset + AppSpacing.xl,
              searchQuery: normalizedQuery,
            ),
        ];
      },
      loading: () => const <Widget>[
        SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.pageHorizontal,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: AppSpacing.sm),
                AppSkeletonHeader(),
                SizedBox(height: AppSpacing.sectionGap),
                AppSkeletonTaskList(),
              ],
            ),
          ),
        ),
      ],
      error: (_, __) => <Widget>[
        SliverToBoxAdapter(
          child: AppEmptyState(
            icon: AppIcons.error_outline,
            message: l10n.authUnknownError,
          ),
        ),
      ],
    );

    return AppSlidableActionScope(
      child: AppLargeTitlePageScaffold(
        title: l10n.navCalendar,
        backgroundColor: InboxPageTokens.canvas(context),
        overlays: [
          Positioned(
            top: AppSpacing.none,
            left: AppSpacing.none,
            right: AppSpacing.none,
            height: MediaQuery.paddingOf(context).top +
                AppLargeTitleTokens.collapsedHeight,
            child: AbsorbPointer(
              child: ColoredBox(
                key: const Key('calendar-collapsed-header-scrim'),
                color: InboxPageTokens.canvas(context),
              ),
            ),
          ),
        ],
        actions: [
          AppInlineHeaderSearch(
            query: _searchQuery,
            hintText: l10n.commonSearch,
            tooltip: l10n.commonSearch,
            onQueryChanged: (value) => setState(() => _searchQuery = value),
          ),
        ],
        slivers: slivers,
      ),
    );
  }
}

bool _sharedTaskMatchesSearch(SharedTask task, String query) {
  return [task.title, task.spaceName, task.note, task.sourceText].any(
    (value) =>
        value != null &&
        value.isNotEmpty &&
        matchSearchText(value, query).matches,
  );
}
