import 'dart:async';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_grid.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_reschedule_info.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_search_dialog.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_task_list_section.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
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
      MaterialPageRoute(builder: (_) => EditTaskPage(task: task)),
    );
  }

  void _toggleTaskComplete(Task task) {
    unawaited(
      ref.read(taskActionsProvider.notifier).setComplete(
            task,
            !task.isCompleted,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final tasksAsync = ref.watch(todayTasksProvider);
    final topInset =
        MediaQuery.paddingOf(context).top + kToolbarHeight - AppSpacing.md - 30;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 136;
    final calendarSectionGap =
        _isCalendarExpanded ? AppSpacing.sectionGap : AppSpacing.xs;

    return AppPageScaffold(
      title: _monthYearTitle(context),
      safeArea: false,
      padding: EdgeInsets.zero,
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            topInset,
            AppSpacing.pageHorizontal,
            bottomInset,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.calendarMonthView,
                        style: AppTypography.titleMedium.copyWith(
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _monthYearTitle(context),
                        style: AppTypography.bodyMedium.copyWith(
                          color: isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    AppIcons.search_outlined,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                  onPressed: () => _showSearch(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            ...tasksAsync.when(
              data: (tasks) {
                final filteredTasks = _filterTasks(tasks);
                final taskCounts = _buildTaskCounts(tasks);
                return [
                  CalendarMonthGrid(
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
                  SizedBox(height: calendarSectionGap),
                  AppSectionHeader(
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
                  const SizedBox(height: AppSpacing.blockGap),
                  if (filteredTasks.isEmpty)
                    AppEmptyState(
                      icon: AppIcons.event_busy_outlined,
                      message: l10n.calendarNoTasks,
                    )
                  else
                    CalendarTaskListSection(
                      tasks: filteredTasks,
                      now: DateTime.now(),
                      onTaskTap: _openTask,
                      onTaskCompleteTap: _toggleTaskComplete,
                    ),
                  const SizedBox(height: AppSpacing.xl),
                  const CalendarRescheduleInfo(),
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
