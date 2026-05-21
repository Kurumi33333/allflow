import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heat_day_cell.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_header.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalendarMonthGrid extends StatelessWidget {
  const CalendarMonthGrid({
    super.key,
    required this.visibleMonth,
    required this.selectedDate,
    required this.today,
    required this.localeTag,
    required this.taskCounts,
    required this.isExpanded,
    required this.onSelectDate,
    required this.onMonthChanged,
    required this.onToggleExpanded,
  });

  final DateTime visibleMonth;
  final DateTime selectedDate;
  final DateTime today;
  final String localeTag;
  final Map<DateTime, int> taskCounts;
  final bool isExpanded;
  final ValueChanged<DateTime> onSelectDate;
  final ValueChanged<DateTime> onMonthChanged;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final monthDates = _visibleDates(visibleMonth);
    final visibleDates =
        isExpanded ? monthDates : _selectedWeekDates(selectedDate);
    final monthTaskCount = monthDates
        .where((date) => _isSameMonth(date, visibleMonth))
        .fold<int>(0, (sum, date) => sum + (taskCounts[date] ?? 0));
    final maxCount = monthDates
        .where((date) => _isSameMonth(date, visibleMonth))
        .fold<int>(0, (max, date) {
      final count = taskCounts[date] ?? 0;
      return count > max ? count : max;
    });
    final labels = _weekdayLabels();

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      borderRadius: AppRadius.xxl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CalendarMonthHeader(
            visibleMonth: visibleMonth,
            selectedDate: selectedDate,
            localeTag: localeTag,
            monthTaskCount: monthTaskCount,
            isExpanded: isExpanded,
            isDark: isDark,
            onPreviousMonth: () => onMonthChanged(
              DateTime(visibleMonth.year, visibleMonth.month - 1),
            ),
            onNextMonth: () => onMonthChanged(
              DateTime(visibleMonth.year, visibleMonth.month + 1),
            ),
            onToggleExpanded: onToggleExpanded,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: labels
                .map(
                  (label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: AppTypography.captionBold,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.sm),
          AnimatedSwitcher(
            duration: AppMotion.duration(context, AppMotion.normal),
            switchInCurve: AppMotion.curve(context, AppMotion.enter),
            switchOutCurve: AppMotion.curve(context, AppMotion.standard),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SizeTransition(
                  sizeFactor: animation,
                  axisAlignment: -1,
                  child: child,
                ),
              );
            },
            child: GridView.builder(
              key: ValueKey(
                '${visibleMonth.year}-${visibleMonth.month}-$isExpanded-${selectedDate.day}',
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleDates.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: AppSpacing.xs,
                mainAxisSpacing: AppSpacing.xs,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final date = visibleDates[index];
                return CalendarHeatDayCell(
                  date: date,
                  localeTag: localeTag,
                  count: taskCounts[date] ?? 0,
                  maxCount: maxCount,
                  isDark: isDark,
                  isInVisibleMonth: _isSameMonth(date, visibleMonth),
                  isSelected: _isSameDay(date, selectedDate),
                  isToday: _isSameDay(date, today),
                  onTap: () => onSelectDate(date),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<String> _weekdayLabels() {
    final monday = DateTime(2024, 1, 1);
    return List.generate(
      7,
      (index) => DateFormat.E(localeTag).format(
        monday.add(Duration(days: index)),
      ),
    );
  }

  List<DateTime> _visibleDates(DateTime month) {
    final monthStart = DateTime(month.year, month.month, 1);
    final monthEnd = DateTime(month.year, month.month + 1, 0);
    final gridStart = monthStart.subtract(
      Duration(days: monthStart.weekday - DateTime.monday),
    );
    final gridEnd = monthEnd.add(
      Duration(days: DateTime.sunday - monthEnd.weekday),
    );
    final totalDays = gridEnd.difference(gridStart).inDays + 1;

    return List.generate(
      totalDays,
      (index) => DateTime(
        gridStart.year,
        gridStart.month,
        gridStart.day + index,
      ),
    );
  }

  List<DateTime> _selectedWeekDates(DateTime selectedDate) {
    final weekStart = selectedDate.subtract(
      Duration(days: selectedDate.weekday - DateTime.monday),
    );
    return List.generate(
      7,
      (index) => DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day + index,
      ),
    );
  }

  bool _isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
