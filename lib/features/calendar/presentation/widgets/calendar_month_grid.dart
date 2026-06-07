import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heat_day_cell.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_header.dart';
import 'package:allflow/shared/widgets/app_embedded_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:motor/motor.dart';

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

  static const dropdownMotionKey = Key('calendar-dropdown-motion');

  @override
  State<CalendarMonthGrid> createState() => _CalendarMonthGridState();
}

class _CalendarMonthGridState extends State<CalendarMonthGrid> {
  static const _daysPerWeek = 7;
  static final _referenceMonday = DateTime(2024, 1, 1);
  var _showExpandedBody = false;

  @override
  void initState() {
    super.initState();
    _showExpandedBody = widget.isExpanded;
  }

  @override
  void didUpdateWidget(covariant CalendarMonthGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded && !oldWidget.isExpanded) {
      _showExpandedBody = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final monthDates = _visibleDates(widget.visibleMonth);
    final selectedWeekDates = _selectedWeekDates(widget.selectedDate);
    final visibleDates = _showExpandedBody ? monthDates : selectedWeekDates;
    final monthWeekCount = monthDates.length ~/ _daysPerWeek;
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

    return Padding(
      padding: cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CalendarMonthHeader(
            visibleMonth: widget.visibleMonth,
            localeTag: widget.localeTag,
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
          const SizedBox(height: AppSpacing.xs),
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
          LayoutBuilder(
            builder: (context, constraints) {
              final selectedWeekIndex = _selectedWeekIndex(
                monthDates,
                widget.selectedDate,
              );
              final rowStride = _calendarRowStride(constraints.maxWidth);

              return SingleMotionBuilder(
                key: CalendarMonthGrid.dropdownMotionKey,
                motion: AppMotion.revealMotion(context),
                value: widget.isExpanded
                    ? AppMotion.visibleProgress
                    : AppMotion.hiddenProgress,
                onAnimationStatusChanged: (status) {
                  if (widget.isExpanded ||
                      status != AnimationStatus.dismissed) {
                    return;
                  }
                  setState(() => _showExpandedBody = false);
                },
                builder: (context, progress, child) {
                  final clamped = progress
                      .clamp(
                        AppMotion.hiddenProgress,
                        AppMotion.visibleProgress,
                      )
                      .toDouble();
                  final collapsedFactor = 1 / monthWeekCount;
                  final heightFactor = _showExpandedBody
                      ? collapsedFactor +
                          (AppMotion.visibleProgress - collapsedFactor) *
                              clamped
                      : AppMotion.visibleProgress;
                  final yOffset = _showExpandedBody
                      ? -selectedWeekIndex *
                          rowStride *
                          (AppMotion.visibleProgress - clamped)
                      : AppMotion.hiddenProgress;

                  return ClipRect(
                    child: Align(
                      alignment: Alignment.topCenter,
                      heightFactor: heightFactor,
                      child: Transform.translate(
                        offset: Offset(0, yOffset),
                        child: child,
                      ),
                    ),
                  );
                },
                child: AppEmbeddedGridView(
                  key: ValueKey(
                    '${widget.visibleMonth.year}-${widget.visibleMonth.month}',
                  ),
                  itemCount: visibleDates.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _daysPerWeek,
                    crossAxisSpacing: AppSpacing.xs,
                    mainAxisSpacing: AppSpacing.xs,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (context, index) {
                    final date = visibleDates[index];
                    return CalendarHeatDayCell(
                      key: ValueKey(date.toIso8601String()),
                      date: date,
                      localeTag: widget.localeTag,
                      count: widget.taskCounts[date] ?? 0,
                      maxCount: maxCount,
                      isDark: isDark,
                      isInVisibleMonth: _isSameMonth(date, widget.visibleMonth),
                      isSelected: _isSameDay(date, widget.selectedDate),
                      isToday: _isSameDay(date, widget.today),
                      isExpanded: widget.isExpanded,
                      onTap: () => widget.onSelectDate(date),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  List<String> _weekdayLabels() {
    return List.generate(
      _daysPerWeek,
      (index) => DateFormat.E(widget.localeTag).format(
        _referenceMonday.add(Duration(days: index)),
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
      _daysPerWeek,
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

  int _selectedWeekIndex(List<DateTime> monthDates, DateTime selectedDate) {
    final index = monthDates.indexWhere(
      (date) => _isSameDay(date, selectedDate),
    );
    if (index < 0) return 0;
    return index ~/ _daysPerWeek;
  }

  double _calendarRowStride(double width) {
    if (!width.isFinite || width <= 0) return 0;
    final gridGap = AppSpacing.xs * (_daysPerWeek - 1);
    final cellExtent = (width - gridGap) / _daysPerWeek;
    return cellExtent + AppSpacing.xs;
  }
}
