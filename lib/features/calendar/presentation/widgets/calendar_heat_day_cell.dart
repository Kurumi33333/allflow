import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heatmap_style.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalendarHeatDayCell extends StatefulWidget {
  const CalendarHeatDayCell({
    super.key,
    required this.date,
    required this.localeTag,
    required this.count,
    required this.maxCount,
    required this.isDark,
    required this.isInVisibleMonth,
    required this.isSelected,
    required this.isToday,
    required this.isExpanded,
    required this.transitionSeed,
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
  final bool isExpanded;
  final int transitionSeed;
  final VoidCallback onTap;

  @override
  State<CalendarHeatDayCell> createState() => _CalendarHeatDayCellState();
}

class _CalendarHeatDayCellState extends State<CalendarHeatDayCell> {
  double _contentOffsetY = 0;

  @override
  void didUpdateWidget(covariant CalendarHeatDayCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transitionSeed == widget.transitionSeed) {
      return;
    }

    final nextOffset = widget.isExpanded ? 8.0 : -8.0;
    setState(() => _contentOffsetY = nextOffset);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      setState(() => _contentOffsetY = 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = resolveCalendarHeatColors(
      isDark: widget.isDark,
      isInVisibleMonth: widget.isInVisibleMonth,
      isSelected: widget.isSelected,
      isToday: widget.isToday,
      count: widget.count,
      maxCount: widget.maxCount,
    );
    final duration = AppMotion.duration(context, AppMotion.fast);
    final curve = AppMotion.curve(context, AppMotion.standard);
    final hasCount = widget.isInVisibleMonth && widget.count > 0;

    return Semantics(
      button: true,
      selected: widget.isSelected,
      label:
          '${DateFormat.yMMMMd(widget.localeTag).format(widget.date)}, ${widget.count}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          child: AnimatedContainer(
            duration: duration,
            curve: curve,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(
                color: colors.border,
                width: widget.isSelected ? 0 : (widget.isToday ? 1 : 0.5),
              ),
            ),
            child: AnimatedSlide(
              duration: duration,
              curve: curve,
              offset: Offset(0, _contentOffsetY / 48),
              child: AnimatedOpacity(
                duration: duration,
                curve: curve,
                opacity: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${widget.date.day}',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.text,
                        fontWeight: widget.isSelected || widget.isToday
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                    if (hasCount)
                      Align(
                        alignment: Alignment.bottomLeft,
                        child: Text(
                          '${widget.count}',
                          style: AppTypography.captionBold.copyWith(
                            color: colors.count,
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: AppSpacing.xs),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
