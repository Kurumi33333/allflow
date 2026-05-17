import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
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

  String _taskSubtitle(Task task) {
    if (task.courseName.isEmpty) {
      return formatTimeOnly(task.dueAt);
    }
    return '${task.courseName} · ${formatTimeOnly(task.dueAt)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final tasksAsync = ref.watch(todayTasksProvider);

    return AppPageScaffold(
      title: _monthYearTitle(context),
      actions: [
        IconButton(
          icon: Icon(Icons.search, color: theme.colorScheme.onSurface),
          onPressed: () => _showSearch(context),
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
      floatingActionButton: _buildMonthViewButton(context),
      children: [
        const SizedBox(height: AppSpacing.sm),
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
                  style: AppTypography.meta.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.blockGap),
              if (filteredTasks.isEmpty)
                AppEmptyState(
                  icon: Icons.event_busy,
                  message: l10n.calendarNoTasks,
                  actionLabel: l10n.calendarPickAnotherDay,
                  onAction: () => _pickDate(context),
                )
              else
                ...filteredTasks.map((task) => _CalendarTaskItem(task: task)),
              const SizedBox(height: AppSpacing.xl),
              _buildRescheduleInfo(context),
              const SizedBox(height: 100),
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
            onTap: () => _selectDate(date),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRescheduleInfo(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AppCard(
      backgroundColor:
          theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
      child: Row(
        children: [
          Icon(Icons.drag_indicator, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              l10n.calendarRescheduleHint,
              style: AppTypography.meta.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthViewButton(BuildContext context) {
    final l10n = context.l10n;
    return FloatingActionButton.extended(
      onPressed: () => _pickDate(context),
      icon: const Icon(Icons.calendar_view_month),
      label: Text(l10n.calendarMonthView),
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
            final allTasks = ref.read(todayTasksProvider).value ?? const [];
            final results = query.isEmpty
                ? const <Task>[]
                : allTasks
                    .where(
                      (task) =>
                          task.title.toLowerCase().contains(query.toLowerCase()),
                    )
                    .toList();
            return AlertDialog(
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
                        prefixIcon: const Icon(Icons.search),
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
                            return ListTile(
                              dense: true,
                              title: Text(task.title),
                              subtitle: Text(_taskSubtitle(task)),
                              onTap: () {
                                Navigator.of(ctx).pop();
                                _selectDate(_clampPickerDate(task.dueAt));
                              },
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
                  onPressed: () => Navigator.of(ctx).pop(),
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
    required this.onTap,
  });

  final String day;
  final String date;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Ink(
            width: 60,
            height: 70,
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: AppTypography.caption.copyWith(
                    color: isSelected
                        ? theme.colorScheme.onPrimary.withValues(alpha: 0.7)
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  date,
                  style: AppTypography.titleLarge.copyWith(
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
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
    final theme = Theme.of(context);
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
            color: theme.colorScheme.outlineVariant,
            width: 2,
          ),
        ),
      ),
      trailing: task.isImportant
          ? Icon(Icons.star, color: theme.colorScheme.tertiary, size: 18)
          : null,
    );
  }
}
