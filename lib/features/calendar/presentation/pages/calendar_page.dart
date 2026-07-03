import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/providers/active_now_provider.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_grid.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_task_list_section.dart';
import 'package:allflow/features/calendar/presentation/providers/calendar_tasks_provider.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/actions/task_space_actions.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_category_analysis_provider.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_category_filter_chips.dart';
import 'package:allflow/features/tasks/utils/task_search.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_inline_header_search.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:allflow/shared/widgets/app_skeleton.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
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
  var _searchQuery = '';
  var _selectedCategoryKey = TaskCategoryPresets.allKey;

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

  void _toggleTaskComplete(Task task, Offset _) {
    final newState = !task.isCompleted;
    AppLog.fireAndReport(
      ref.read(taskActionsProvider.notifier).setComplete(task, newState),
      module: 'calendar',
      operation: 'toggle task complete failed',
    );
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final now = ref.watch(activeNowProvider).value ?? DateTime.now();
    final categoryAnalyzingTaskIds = ref.watch(taskCategoryAnalysisProvider);
    final calendarDataAsync =
        ref.watch(calendarPageDataProvider(_selectedDate));
    final bottomInset = AppPageLayoutTokens.bottomInset(context);
    final calendarSectionGap =
        _isCalendarExpanded ? AppSpacing.sectionGap : AppSpacing.xs;

    final slivers = calendarDataAsync.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      data: (data) {
        final normalizedQuery = _searchQuery.trim();
        final isSearching = normalizedQuery.isNotEmpty;
        final categorySource = isSearching ? data.tasks : data.selectedTasks;
        final categoryFilteredTasks = filterTasksByCategory(
          categorySource,
          _selectedCategoryKey,
        );
        final filteredTasks = isSearching
            ? searchTasks(categoryFilteredTasks, normalizedQuery)
            : categoryFilteredTasks;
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
                    isExpanded: _isCalendarExpanded,
                    onSelectDate: _selectDate,
                    onMonthChanged: _changeMonth,
                    onSelectToday: () => _selectToday(now),
                    onToggleExpanded: () => setState(
                      () => _isCalendarExpanded = !_isCalendarExpanded,
                    ),
                  ),
                  SizedBox(height: calendarSectionGap),
                  TaskCategoryFilterChips(
                    selectedKey: _selectedCategoryKey,
                    onChanged: (value) =>
                        setState(() => _selectedCategoryKey = value),
                  ),
                  const SizedBox(height: AppSpacing.blockGap),
                  AppSectionHeader(
                    title:
                        isSearching ? l10n.commonSearch : _dayHeader(context),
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
                ],
              ),
            ),
          ),
          if (filteredTasks.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal,
              ),
              sliver: SliverToBoxAdapter(
                child: AppEmptyState(
                  icon: AppIcons.event_busy_outlined,
                  message: l10n.calendarNoTasks,
                  variant: AppEmptyStateVariant.quiet,
                ),
              ),
            )
          else
            CalendarTaskListSliver(
              tasks: filteredTasks,
              now: now,
              onTaskTap: _openTask,
              onTaskCompleteTap: _toggleTaskComplete,
              onTaskDelete: _handleDeleteTap,
              onTaskSendToSpace: _handleSendToSpace,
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
