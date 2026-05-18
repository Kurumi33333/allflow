import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';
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
    return DateFormat.MMMMd(_localeTag(context))
        .add_EEEE()
        .format(_selectedDate);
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

  String _taskSubtitle(Task task) {
    if (task.courseName.isEmpty) {
      return formatTimeOnly(task.dueAt);
    }
    return '${task.courseName} · ${formatTimeOnly(task.dueAt)}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final tasksAsync = ref.watch(todayTasksProvider);

    return AppPageScaffold(
      title: _monthYearTitle(context),
      floatingActionButton: _buildMonthViewButton(context),
      children: [
        AppPageHeader(
          title: _monthYearTitle(context),
          trailing: IconButton(
            icon: Icon(Icons.search_outlined,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary),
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
                ...filteredTasks.map((task) => _CalendarTaskItem(task: task)),
              const SizedBox(height: AppSpacing.xl),
              _buildRescheduleInfo(context),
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
          return _DateChip(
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

  Widget _buildRescheduleInfo(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return AppCard(
      backgroundColor:
          isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary,
      showShadow: false,
      child: Row(
        children: [
          Icon(Icons.drag_indicator_outlined,
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.textTertiary,
              size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              l10n.calendarRescheduleHint,
              style: AppTypography.meta.copyWith(
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthViewButton(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return FloatingActionButton.extended(
      onPressed: () => _pickDate(context),
      backgroundColor: isDark ? AppColors.darkSurfaceRaised : Colors.white,
      foregroundColor: isDark ? AppColors.darkPrimary : AppColors.primary,
      icon: const Icon(Icons.calendar_view_month_outlined, size: 20),
      label: Text(
        l10n.calendarMonthView,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      elevation: 2,
    );
  }

  void _showSearch(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final allTasks =
                ref.read(todayTasksProvider).value ?? const [];
            final results = query.isEmpty
                ? const <Task>[]
                : allTasks
                    .where(
                      (task) => task.title
                          .toLowerCase()
                          .contains(query.toLowerCase()),
                    )
                    .toList();
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              title: Text(_monthYearTitle(context)),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: l10n.calendarNoTasks,
                        prefixIcon:
                            const Icon(Icons.search_outlined, size: 20),
                      ),
                      onChanged: (value) =>
                          setDialogState(() => query = value),
                    ),
                    if (results.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 280),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: results.length,
                          itemBuilder: (_, i) {
                            final task = results[i];
                            return InkWell(
                              onTap: () {
                                Navigator.of(ctx).maybePop();
                                _selectDate(
                                    _clampPickerDate(task.dueAt));
                              },
                              borderRadius:
                                  BorderRadius.circular(AppRadius.sm),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.sm + 2,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.border,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                        width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            task.title,
                                            style: AppTypography
                                                .cardTitle
                                                .copyWith(
                                              color: AppColors
                                                  .textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _taskSubtitle(task),
                                            style:
                                                AppTypography.meta,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).maybePop(),
                  child: Text(l10n.commonClose),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.day,
    required this.date,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final String day;
  final String date;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            width: 54,
            height: 60,
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                  : (isDark
                      ? AppColors.darkSurfaceSecondary
                      : AppColors.surfaceSecondary),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: AppTypography.caption.copyWith(
                    color: isSelected
                        ? Colors.white.withValues(alpha: 0.7)
                        : (isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.textTertiary),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  date,
                  style: AppTypography.titleLarge.copyWith(
                    color: isSelected
                        ? Colors.white
                        : (isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarTaskItem extends StatelessWidget {
  const _CalendarTaskItem({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitle = task.courseName.isEmpty
        ? formatTimeOnly(task.dueAt)
        : '${task.courseName} · ${formatTimeOnly(task.dueAt)}';
    return AppTaskCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      title: task.title,
      subtitle: subtitle,
      leading: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.border,
            width: 2,
          ),
        ),
      ),
      trailing: task.isImportant
          ? Icon(Icons.star,
              color: isDark ? AppColors.darkWarning : AppColors.warning,
              size: 18)
          : null,
    );
  }
}
