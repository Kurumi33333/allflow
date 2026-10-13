import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_date_math.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heat_day_cell.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_holiday_label.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_header.dart';
import 'package:allflow/features/calendar/presentation/providers/calendar_tasks_provider.dart';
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
    required this.dayMarkers,
    required this.isExpanded,
    required this.onSelectDate,
    required this.onMonthChanged,
    required this.onSelectToday,
    required this.onToggleExpanded,
    this.gridHorizontalPadding = AppSpacing.cardPadding,
    this.headerHorizontalPadding = AppSpacing.none,
    this.horizontalSpacing = AppSpacing.xs,
  });

  final DateTime visibleMonth;
  final DateTime selectedDate;
  final DateTime today;
  final String localeTag;
  final Map<DateTime, int> taskCounts;
  final Map<DateTime, CalendarDayTaskMarkers> dayMarkers;
  final bool isExpanded;
  final ValueChanged<DateTime> onSelectDate;
  final ValueChanged<DateTime> onMonthChanged;
  final VoidCallback onSelectToday;
  final VoidCallback onToggleExpanded;
  final double gridHorizontalPadding;
  final double headerHorizontalPadding;
  final double horizontalSpacing;

  static const dropdownMotionKey = Key('calendar-dropdown-motion');
  static const viewportKey = Key('calendar-dropdown-viewport');
  static const repaintBoundaryKey = Key('calendar-grid-repaint-boundary');

  @override
  State<CalendarMonthGrid> createState() => _CalendarMonthGridState();
}

class _CalendarMonthGridState extends State<CalendarMonthGrid> {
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
    final monthDates = calendarVisibleDates(widget.visibleMonth);
    final selectedWeekDates = calendarSelectedWeekDates(widget.selectedDate);
    final visibleDates = _showExpandedBody ? monthDates : selectedWeekDates;
    final monthWeekCount = monthDates.length ~/ calendarDaysPerWeek;
    final maxCount = monthDates
        .where((date) => isSameMonth(date, widget.visibleMonth))
        .fold<int>(0, (max, date) {
      final count = widget.taskCounts[date] ?? 0;
      return count > max ? count : max;
    });
    final labels = _weekdayLabels();
    final effectiveCardPadding = EdgeInsets.fromLTRB(
      widget.gridHorizontalPadding,
      AppSpacing.md,
      widget.gridHorizontalPadding,
      AppSpacing.md,
    );

    return Padding(
      padding: effectiveCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.headerHorizontalPadding,
            ),
            child: CalendarMonthHeader(
              visibleMonth: widget.visibleMonth,
              selectedDate: widget.selectedDate,
              today: widget.today,
              localeTag: widget.localeTag,
              isExpanded: widget.isExpanded,
              isDark: isDark,
              onPreviousMonth: () => widget.onMonthChanged(
                DateTime(
                  widget.visibleMonth.year,
                  widget.visibleMonth.month - 1,
                ),
              ),
              onNextMonth: () => widget.onMonthChanged(
                DateTime(
                  widget.visibleMonth.year,
                  widget.visibleMonth.month + 1,
                ),
              ),
              onSelectToday: widget.onSelectToday,
              onToggleExpanded: widget.onToggleExpanded,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppPageLayoutTokens.calendarGridMaxWidth,
              ),
              child: Row(
                children: labels
                    .map(
                      (label) => Expanded(
                        child: Center(
                          child: Text(
                            label,
                            style: AppTypography.captionBold.copyWith(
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
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppPageLayoutTokens.calendarGridMaxWidth,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final selectedWeekIndex = calendarSelectedWeekIndex(
                    monthDates,
                    widget.selectedDate,
                  );
                  final rowStride = calendarRowStride(
                    constraints.maxWidth,
                    spacing: widget.horizontalSpacing,
                    verticalSpacing: AppSpacing.xs,
                  );
                  final collapsedHeight = calendarGridHeight(
                    constraints.maxWidth,
                    rowCount: 1,
                    spacing: widget.horizontalSpacing,
                    verticalSpacing: AppSpacing.xs,
                  );
                  final expandedHeight = calendarGridHeight(
                    constraints.maxWidth,
                    rowCount: monthWeekCount,
                    spacing: widget.horizontalSpacing,
                    verticalSpacing: AppSpacing.xs,
                  );
                  final bodyHeight =
                      _showExpandedBody ? expandedHeight : collapsedHeight;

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
                      final viewportHeight = _showExpandedBody
                          ? collapsedHeight +
                              (expandedHeight - collapsedHeight) * clamped
                          : collapsedHeight;
                      final yOffset = _showExpandedBody
                          ? -selectedWeekIndex *
                              rowStride *
                              (AppMotion.visibleProgress - clamped)
                          : AppMotion.hiddenProgress;

                      return ClipRect(
                        child: SizedBox(
                          key: CalendarMonthGrid.viewportKey,
                          height: viewportHeight,
                          child: OverflowBox(
                            alignment: Alignment.topCenter,
                            minWidth: constraints.maxWidth,
                            maxWidth: constraints.maxWidth,
                            minHeight: bodyHeight,
                            maxHeight: bodyHeight,
                            child: Transform.translate(
                              offset: Offset(0, yOffset),
                              child: child,
                            ),
                          ),
                        ),
                      );
                    },
                    child: RepaintBoundary(
                      key: CalendarMonthGrid.repaintBoundaryKey,
                      child: SizedBox(
                        height: bodyHeight,
                        child: AppEmbeddedGridView(
                          key: ValueKey(
                            '${widget.visibleMonth.year}-${widget.visibleMonth.month}',
                          ),
                          itemCount: visibleDates.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: calendarDaysPerWeek,
                            crossAxisSpacing: widget.horizontalSpacing,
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
                              markers: widget.dayMarkers[date],
                              maxCount: maxCount,
                              isDark: isDark,
                              isInVisibleMonth:
                                  isSameMonth(date, widget.visibleMonth),
                              isSelected: isSameDay(date, widget.selectedDate),
                              isToday: isSameDay(date, widget.today),
                              isExpanded: widget.isExpanded,
                              holidayLabel: CalendarHolidayLabel.resolve(
                                date: date,
                                localeTag: widget.localeTag,
                              ),
                              onTap: () => widget.onSelectDate(date),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _weekdayLabels() {
    return List.generate(
      calendarDaysPerWeek,
      (index) => DateFormat('EEEEE', widget.localeTag).format(
        _referenceMonday.add(Duration(days: index)),
      ),
    );
  }
}
