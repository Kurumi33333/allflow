const calendarDaysPerWeek = 7;

List<DateTime> calendarVisibleDates(DateTime month) {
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

List<DateTime> calendarSelectedWeekDates(DateTime selectedDate) {
  final weekStart = selectedDate.subtract(
    Duration(days: selectedDate.weekday - DateTime.monday),
  );
  return List.generate(
    calendarDaysPerWeek,
    (index) => DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day + index,
    ),
  );
}

bool isSameMonth(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month;
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

int calendarSelectedWeekIndex(
    List<DateTime> monthDates, DateTime selectedDate) {
  final index = monthDates.indexWhere(
    (date) => isSameDay(date, selectedDate),
  );
  if (index < 0) return 0;
  return index ~/ calendarDaysPerWeek;
}

double calendarRowStride(
  double width, {
  required double spacing,
  double? verticalSpacing,
}) {
  if (!width.isFinite || width <= 0) return 0;
  final gridGap = spacing * (calendarDaysPerWeek - 1);
  final cellExtent = (width - gridGap) / calendarDaysPerWeek;
  return cellExtent + (verticalSpacing ?? spacing);
}

double calendarGridHeight(
  double width, {
  required int rowCount,
  required double spacing,
  double? verticalSpacing,
}) {
  if (rowCount <= 0) return 0;
  final rowGap = verticalSpacing ?? spacing;
  return calendarRowStride(
            width,
            spacing: spacing,
            verticalSpacing: rowGap,
          ) *
          rowCount -
      rowGap;
}
