import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_date_chip.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_reschedule_info.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_search_dialog.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_task_item.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_pill_action_button.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  late DateTime _selectedDate;

  DateTime get _pickerFirstDate =>
      _normalizeDate(DateTime.now().subtract(const Duration(days: 365)));

  DateTime get _pickerLastDate =>
      _normalizeDate(DateTime.now().add(const Duration(days: 365)));

  @override
  void initState() {
    super.initState();
    _selectedDate = _normalizeDate(DateTime.now());
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime _clampPickerDate(DateTime date) {
    final normalized = _normalizeDate(date);
    if (normalized.isBefore(_pickerFirstDate)) return _pickerFirstDate;
    if (normalized.isAfter(_pickerLastDate)) return _pickerLastDate;
    return normalized;
  }

  List<Task> _filterTasks(List<Task> tasks) {
    final selectedDay = _normalizeDate(_selectedDate);
    return tasks.where((task) {
      final dueDay = _normalizeDate(task.dueAt);
      return dueDay.isAtSameMomentAs(selectedDay);
    }).toList();
  }

  List<DateTime> get _weekDays {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  void _selectDate(DateTime date) {
    setState(() => _selectedDate = _normalizeDate(date));
  }

  String _localeTag(BuildContext context) {
    return Localizations.localeOf(context).toLanguageTag();
  }

  String _monthYearTitle(BuildContext context) {
    return DateFormat.yMMMM(_localeTag(context)).format(_selectedDate);
  }

  String _dayHeader(BuildContext context) {
    return DateFormat.MMMMd(_localeTag(context)).add_EEEE().format(_selectedDate);
  }

  String _weekdayLabel(BuildContext context, DateTime date) {
    return DateFormat.E(_localeTag(context)).format(date);
  }

  String _dayNumberLabel(DateTime date) => '${date.day}';

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _clampPickerDate(_selectedDate),
      firstDate: _pickerFirstDate,
      lastDate: _pickerLastDate,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (!mounted || picked == null) return;
    _selectDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final tasksAsync = ref.watch(todayTasksProvider);

    return AppPageScaffold(
      title: _monthYearTitle(context),
      safeArea: false,
      padding: EdgeInsets.zero,
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.pageTop,
              AppSpacing.pageHorizontal,
              140,
            ),
            children: [
              AppPageHeader(
                title: _monthYearTitle(context),
                trailing: IconButton(
                  icon: Icon(
                    Icons.search_outlined,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                  onPressed: () => _showSearch(context),
                ),
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              _buildWeekRow(context),
              const SizedBox(height: AppSpacing.sectionGap),
              ...tasksAsync.when(
                data: (tasks) {
                  final filteredTasks = _filterTasks(tasks);
                  return [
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
                        icon: Icons.event_busy_outlined,
                        message: l10n.calendarNoTasks,
                        actionLabel: l10n.calendarPickAnotherDay,
                        onAction: () => _pickDate(context),
                      )
                    else
                      ...filteredTasks.map((task) => CalendarTaskItem(task: task)),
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
                    icon: Icons.error_outline,
                    message: l10n.authUnknownError,
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            right: 20,
            bottom: AppSpacing.floatingActionBottom,
            child: AppPillActionButton(
              label: l10n.calendarMonthView,
              icon: const Icon(Icons.calendar_view_month_outlined),
              variant: AppPillActionButtonVariant.secondary,
              onPressed: () => _pickDate(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekRow(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageHorizontal - AppSpacing.md,
      ),
      child: Row(
        children: _weekDays.asMap().entries.map((entry) {
          final date = entry.value;
          final isSelected = _isSameDay(date, _selectedDate);
          return CalendarDateChip(
            day: _weekdayLabel(context, date),
            date: _dayNumberLabel(date),
            isSelected: isSelected,
            isDark: isDark,
            onTap: () => _selectDate(date),
          );
        }).toList(),
      ),
    );
  }


  void _showSearch(BuildContext context) {
    showCalendarSearchDialog(
      context: context,
      title: _monthYearTitle(context),
      tasks: ref.read(todayTasksProvider).value ?? const [],
      onSelectTaskDate: (date) => _selectDate(_clampPickerDate(date)),
    );
  }
}
