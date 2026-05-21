import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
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
    required this.onSelectDate,
    required this.onMonthChanged,
  });

  final DateTime visibleMonth;
  final DateTime selectedDate;
  final DateTime today;
  final String localeTag;
  final Map<DateTime, int> taskCounts;
  final ValueChanged<DateTime> onSelectDate;
  final ValueChanged<DateTime> onMonthChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final monthDates = _visibleDates(visibleMonth);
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
          Row(
            children: [
              _MonthNavButton(
                icon: Icons.chevron_left_rounded,
                isDark: isDark,
                onTap: () => onMonthChanged(
                  DateTime(visibleMonth.year, visibleMonth.month - 1),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat.yMMMM(localeTag).format(visibleMonth),
                      style: AppTypography.titleLarge.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      context.l10n.calendarTaskCount(monthTaskCount),
                      style: AppTypography.caption.copyWith(
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _MonthNavButton(
                icon: Icons.chevron_right_rounded,
                isDark: isDark,
                onTap: () => onMonthChanged(
                  DateTime(visibleMonth.year, visibleMonth.month + 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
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
          const SizedBox(height: AppSpacing.sm),
          AnimatedSwitcher(
            duration: AppMotion.duration(context, AppMotion.normal),
            switchInCurve: AppMotion.curve(context, AppMotion.enter),
            switchOutCurve: AppMotion.curve(context, AppMotion.standard),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: GridView.builder(
              key: ValueKey('${visibleMonth.year}-${visibleMonth.month}'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: monthDates.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: AppSpacing.xs,
                mainAxisSpacing: AppSpacing.xs,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final date = monthDates[index];
                return _CalendarHeatDayCell(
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

  bool _isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _MonthNavButton extends StatelessWidget {
  const _MonthNavButton({
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color:
          isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _CalendarHeatDayCell extends StatelessWidget {
  const _CalendarHeatDayCell({
    required this.date,
    required this.localeTag,
    required this.count,
    required this.maxCount,
    required this.isDark,
    required this.isInVisibleMonth,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final String localeTag;
  final int count;
  final int maxCount;
  final bool isDark;
  final bool isInVisibleMonth;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = _resolveColors();
    final duration = AppMotion.duration(context, AppMotion.fast);
    final curve = AppMotion.curve(context, AppMotion.standard);

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${DateFormat.yMMMMd(localeTag).format(date)}, $count',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: AnimatedContainer(
            duration: duration,
            curve: curve,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: colors.border,
                width: isSelected || isToday ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${date.day}',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.text,
                    fontWeight: isSelected || isToday
                        ? FontWeight.w700
                        : FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (isInVisibleMonth && count > 0)
                  Text(
                    '$count',
                    style: AppTypography.captionBold.copyWith(
                      color: colors.count,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _CalendarHeatColors _resolveColors() {
    if (!isInVisibleMonth) {
      return _CalendarHeatColors(
        background: Colors.transparent,
        border: Colors.transparent,
        text: isDark
            ? AppColors.darkTextTertiary.withValues(alpha: 0.58)
            : AppColors.textTertiary.withValues(alpha: 0.72),
        count: Colors.transparent,
      );
    }

    if (isSelected) {
      return _CalendarHeatColors(
        background: isDark ? AppColors.darkPrimary : AppColors.primary,
        border: isDark ? AppColors.darkPrimary : AppColors.primaryStrong,
        text: Colors.white,
        count: Colors.white.withValues(alpha: 0.82),
      );
    }

    if (count <= 0) {
      return _CalendarHeatColors(
        background: isDark
            ? AppColors.darkSurfaceSecondary
            : AppColors.surfaceSecondary,
        border: isToday
            ? (isDark ? AppColors.darkPrimary : AppColors.primary)
            : (isDark ? AppColors.darkBorder : AppColors.borderSubtle),
        text: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        count: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
      );
    }

    final intensity = _heatIntensity();
    final lightAlpha = [0.12, 0.18, 0.26, 0.36][intensity];
    final darkAlpha = [0.18, 0.24, 0.32, 0.42][intensity];
    return _CalendarHeatColors(
      background: (isDark ? AppColors.darkPrimary : AppColors.primary)
          .withValues(alpha: isDark ? darkAlpha : lightAlpha),
      border: isToday
          ? (isDark ? AppColors.darkPrimary : AppColors.primaryStrong)
          : Colors.transparent,
      text: isDark ? AppColors.darkTextPrimary : AppColors.primaryStrong,
      count: isDark ? AppColors.darkPrimary : AppColors.primaryStrong,
    );
  }

  int _heatIntensity() {
    if (maxCount <= 1) {
      return 3;
    }
    final ratio = count / maxCount;
    if (ratio <= 0.25) {
      return 0;
    }
    if (ratio <= 0.5) {
      return 1;
    }
    if (ratio <= 0.75) {
      return 2;
    }
    return 3;
  }
}

class _CalendarHeatColors {
  const _CalendarHeatColors({
    required this.background,
    required this.border,
    required this.text,
    required this.count,
  });

  final Color background;
  final Color border;
  final Color text;
  final Color count;
}
