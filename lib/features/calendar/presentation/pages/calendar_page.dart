import 'dart:async';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_grid.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_search_dialog.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_task_list_section.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  late DateTime _selectedDate;
  late DateTime _visibleMonth;
  var _isCalendarExpanded = false;

  @override
  void initState() {
    super.initState();
    final today = _normalizeDate(DateTime.now());
    _selectedDate = today;
    _visibleMonth = DateTime(today.year, today.month);
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime _monthStart(DateTime date) {
    return DateTime(date.year, date.month);
  }

  List<Task> _filterTasks(List<Task> tasks) {
    final selectedDay = _normalizeDate(_selectedDate);
    return tasks.where((task) {
      final dueDay = _normalizeDate(task.dueAt);
      return dueDay.isAtSameMomentAs(selectedDay);
    }).toList();
  }

  Map<DateTime, int> _buildTaskCounts(List<Task> tasks) {
    final counts = <DateTime, int>{};
    for (final task in tasks) {
      final day = _normalizeDate(task.dueAt);
      counts.update(day, (value) => value + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = _normalizeDate(date);
      _visibleMonth = _monthStart(date);
    });
  }

  void _changeMonth(DateTime month) {
    final nextMonth = _monthStart(month);
    setState(() {
      _visibleMonth = nextMonth;
      final lastDay = DateTime(nextMonth.year, nextMonth.month + 1, 0).day;
      final nextDay = _selectedDate.month == nextMonth.month &&
              _selectedDate.year == nextMonth.year
          ? _selectedDate.day
          : 1;
      _selectedDate = DateTime(
        nextMonth.year,
        nextMonth.month,
        nextDay > lastDay ? lastDay : nextDay,
      );
    });
  }

  String _localeTag(BuildContext context) {
    return Localizations.localeOf(context).toLanguageTag();
  }

  String _monthYearTitle(BuildContext context) {
    return DateFormat.yMMMM(_localeTag(context)).format(_visibleMonth);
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

  void _toggleTaskComplete(Task task, Offset _) {
    final newState = !task.isCompleted;
    unawaited(
      ref.read(taskActionsProvider.notifier).setComplete(task, newState),
    );
  }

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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final tasksAsync = ref.watch(todayTasksProvider);
    final bottomInset = AppPageLayoutTokens.bottomInset(context);
    final calendarSectionGap =
        _isCalendarExpanded ? AppSpacing.sectionGap : AppSpacing.xs;

    return AppPageScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.none,
            AppPageLayoutTokens.headerActionContentInset(context),
            AppSpacing.none,
            bottomInset,
          ),
          children: [
            ...tasksAsync.when(
              data: (tasks) {
                final filteredTasks = _filterTasks(tasks);
                final taskCounts = _buildTaskCounts(tasks);
                return [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal,
                    ),
                    child: CalendarMonthGrid(
                      visibleMonth: _visibleMonth,
                      selectedDate: _selectedDate,
                      today: _normalizeDate(DateTime.now()),
                      localeTag: _localeTag(context),
                      taskCounts: taskCounts,
                      isExpanded: _isCalendarExpanded,
                      onSelectDate: _selectDate,
                      onMonthChanged: _changeMonth,
                      onToggleExpanded: () => setState(
                        () => _isCalendarExpanded = !_isCalendarExpanded,
                      ),
                    ),
                  ),
                  SizedBox(height: calendarSectionGap),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal,
                    ),
                    child: AppSectionHeader(
                      title: _dayHeader(context),
                      trailing: Text(
                        l10n.calendarTaskCount(filteredTasks.length),
                        style: AppTypography.captionBold.copyWith(
                          color: isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.blockGap),
                  if (filteredTasks.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageHorizontal,
                      ),
                      child: AppEmptyState(
                        icon: AppIcons.event_busy_outlined,
                        message: l10n.calendarNoTasks,
                        variant: AppEmptyStateVariant.quiet,
                      ),
                    )
                  else
                    CalendarTaskListSection(
                      tasks: filteredTasks,
                      now: DateTime.now(),
                      onTaskTap: _openTask,
                      onTaskCompleteTap: _toggleTaskComplete,
                      onTaskDelete: _handleDeleteTap,
                      horizontalInset: AppSpacing.pageHorizontal,
                    ),
                  const SizedBox(height: AppSpacing.xl),
                ];
              },
              loading: () => const [
                Padding(
                  padding: EdgeInsets.only(top: AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (_, __) => [
                AppEmptyState(
                  icon: AppIcons.error_outline,
                  message: l10n.authUnknownError,
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        AppHeaderRoundIconAction(
          icon: AppIcons.search_outlined,
          tooltip: l10n.commonSearch,
          onPressed: () => _showSearch(context),
        ),
      ],
    );
  }

  void _showSearch(BuildContext context) {
    showCalendarSearchDialog(
      context: context,
      title: _monthYearTitle(context),
      tasks: ref.read(todayTasksProvider).value ?? const [],
      onSelectTaskDate: _selectDate,
    );
  }
}
