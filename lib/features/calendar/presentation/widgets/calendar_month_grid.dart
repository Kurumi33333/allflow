import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heat_day_cell.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_header.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalendarMonthGrid extends StatefulWidget {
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
  State<CalendarMonthGrid> createState() => _CalendarMonthGridState();
}

class _CalendarMonthGridState extends State<CalendarMonthGrid>
    with TickerProviderStateMixin {
  int _transitionSeed = 0;

  @override
  void didUpdateWidget(covariant CalendarMonthGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isExpanded != widget.isExpanded) {
      _transitionSeed++;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final monthDates = _visibleDates(widget.visibleMonth);
    final visibleDates = widget.isExpanded
        ? monthDates
        : _selectedWeekDates(widget.selectedDate);
    final monthTaskCount = monthDates
        .where((date) => _isSameMonth(date, widget.visibleMonth))
        .fold<int>(0, (sum, date) => sum + (widget.taskCounts[date] ?? 0));
    final maxCount = monthDates
        .where((date) => _isSameMonth(date, widget.visibleMonth))
        .fold<int>(0, (max, date) {
      final count = widget.taskCounts[date] ?? 0;
      return count > max ? count : max;
    });
    final labels = _weekdayLabels();
    final cardPadding = const EdgeInsets.fromLTRB(
      AppSpacing.cardPadding,
      AppSpacing.md,
      AppSpacing.cardPadding,
      AppSpacing.md,
    );

    return AppCard(
      padding: cardPadding,
      borderRadius: AppRadius.xxl,
      borderColor: Colors.transparent,
      showShadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CalendarMonthHeader(
            visibleMonth: widget.visibleMonth,
            selectedDate: widget.selectedDate,
            localeTag: widget.localeTag,
            monthTaskCount: monthTaskCount,
            isExpanded: widget.isExpanded,
            isDark: isDark,
            onPreviousMonth: () => widget.onMonthChanged(
              DateTime(widget.visibleMonth.year, widget.visibleMonth.month - 1),
            ),
            onNextMonth: () => widget.onMonthChanged(
              DateTime(widget.visibleMonth.year, widget.visibleMonth.month + 1),
            ),
            onToggleExpanded: widget.onToggleExpanded,
          ),
          AnimatedSize(
            duration: AppMotion.sectionExpand,
            curve: AppMotion.standard,
            alignment: Alignment.topCenter,
            child: ClipRect(
              child: Column(
                key: ValueKey(
                  '${widget.visibleMonth.year}-${widget.visibleMonth.month}-${widget.isExpanded}',
                ),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: widget.isExpanded ? AppSpacing.xs : AppSpacing.sm),
                  if (widget.isExpanded) ...[
                    Row(
                      children: labels
                          .map(
                            (label) => Expanded(
                              child: Center(
                                child: Text(
                                  label,
                                  style: AppTypography.captionBold.copyWith(
                                    letterSpacing: 0.2,
                                    color: isDark
                                        ? AppColors.darkTextTertiary
                                        : AppColors.textTertiary,
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  GridView.builder(
                    key: ValueKey(
                      '${widget.visibleMonth.year}-${widget.visibleMonth.month}-${widget.isExpanded}',
                    ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: visibleDates.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                      childAspectRatio: 1,
                    ),
                    itemBuilder: (context, index) {
                      final date = visibleDates[index];
                      return CalendarHeatDayCell(
                        date: date,
                        localeTag: widget.localeTag,
                        count: widget.taskCounts[date] ?? 0,
                        maxCount: maxCount,
                        isDark: isDark,
                        isInVisibleMonth: _isSameMonth(date, widget.visibleMonth),
                        isSelected: _isSameDay(date, widget.selectedDate),
                        isToday: _isSameDay(date, widget.today),
                        isExpanded: widget.isExpanded,
                        transitionSeed: _transitionSeed,
                        onTap: () => widget.onSelectDate(date),
                      );
                    },
                  ),
                ],
              ),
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
      (index) => DateFormat.E(widget.localeTag).format(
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
