import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_date_math.dart';
import 'package:allflow/features/calendar/presentation/models/calendar_schedule_entry.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

class CalendarDayTimeline extends StatelessWidget {
  const CalendarDayTimeline({
    super.key,
    required this.tasks,
    this.sharedTasks = const [],
    required this.now,
    required this.selectedDate,
    this.onOpenAgenda,
    this.showTrack = true,
  });

  static const timelineKey = ValueKey('calendar-day-timeline');
  static const _hours = [0, 6, 12, 18, 24];
  static const _labelWidth = AppSpacing.lg;

  final List<Task> tasks;
  final List<SharedTask> sharedTasks;
  final DateTime now;
  final DateTime selectedDate;
  final VoidCallback? onOpenAgenda;
  final bool showTrack;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isToday = isSameDay(selectedDate, now);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: InboxPageTokens.secondaryFill(context),
        shape: AppShapes.smoothRect(AppSpacing.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.md3,
        ),
        child: _buildContent(context, colors, isToday),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppColorsExtension colors,
    bool isToday,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onOpenAgenda != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs2),
            child: Row(
              children: [
                Text(
                  context.l10n.calendarTimelineTitle,
                  style: AppTypography.captionBold.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const Spacer(),
                AppPressableSurface(
                  onPressed: onOpenAgenda,
                  semanticLabel: context.l10n.calendarAgendaOpen,
                  customBorder: AppShapes.smoothRect(AppRadius.sm),
                  constraints: const BoxConstraints(
                    minHeight: AppActionTokens.iconBtnSizeSm,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xs2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.calendarAgendaOpen,
                        style: AppTypography.captionBold.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs2),
                      Icon(
                        AppIcons.chevron_right,
                        size: AppSpacing.sm2,
                        color: colors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        if (showTrack)
          Semantics(
            label: context.l10n
                .calendarTimelineSemantics(tasks.length + sharedTasks.length),
            child: ExcludeSemantics(
              child: SizedBox(
                key: timelineKey,
                height: AppSpacing.xl,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final trackStart = AppSpacing.xs;
                    final trackWidth = width - AppSpacing.sm;
                    final trackY = AppSpacing.xs2;
                    final taskClusters = _clusterTasks(trackStart, trackWidth);
                    final labelStyle = AppTypography.micro.copyWith(
                      color: colors.textTertiary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    );
                    final children = <Widget>[
                      Positioned(
                        left: trackStart,
                        right: trackStart,
                        top: trackY,
                        height: AppSpacing.micro / 2,
                        child: ColoredBox(color: colors.surfaceMuted),
                      ),
                      for (final hour in _hours)
                        Positioned(
                          left: _trackX(hour / 24, trackStart, trackWidth),
                          top: trackY - AppSpacing.micro,
                          child: SizedBox(
                            width: AppSpacing.micro / 2,
                            height: AppSpacing.xs,
                            child: ColoredBox(color: colors.border),
                          ),
                        ),
                      for (var index = 0; index < taskClusters.length; index++)
                        _taskMarker(
                          taskClusters[index],
                          index: index,
                          width: width,
                          trackY: trackY,
                          now: now,
                          colors: colors,
                        ),
                      for (final hour in _hours)
                        Positioned(
                          left: _labelLeft(hour, width, trackStart, trackWidth),
                          top: AppSpacing.md3,
                          width: _labelWidth,
                          child: Text(
                            hour.toString().padLeft(2, '0'),
                            textAlign: _labelAlignment(hour),
                            style: labelStyle,
                          ),
                        ),
                    ];

                    if (isToday) {
                      final nowMinute = now.hour * 60 + now.minute;
                      final nowX = trackStart + trackWidth * (nowMinute / 1440);
                      children.add(
                        Positioned(
                          left: nowX - AppSpacing.micro / 2,
                          top: AppSpacing.xs,
                          width: AppSpacing.micro,
                          height: AppSpacing.md3,
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: colors.primary,
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ),
                      );
                    }

                    return Stack(
                      clipBehavior: Clip.none,
                      children: children,
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }

  Positioned _taskMarker(
    _TimelineTaskCluster cluster, {
    required int index,
    required double width,
    required double trackY,
    required DateTime now,
    required AppColorsExtension colors,
  }) {
    final markerWidth = cluster.markerWidth;
    final left = (cluster.centerX - markerWidth / 2)
        .clamp(0.0, width - markerWidth)
        .toDouble();
    final top = trackY - AppSpacing.md3 / 2;
    final marker = cluster.count == 1
        ? SizedBox.square(
            key: ValueKey('calendar-day-timeline-marker-$index'),
            dimension: AppSpacing.xs2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _taskColor(cluster.entries.single, now, colors),
                shape: BoxShape.circle,
              ),
            ),
          )
        : SizedBox(
            key: ValueKey('calendar-day-timeline-marker-$index'),
            width: markerWidth,
            height: AppSpacing.md3,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.primaryLight,
                shape: AppShapes.smoothRect(AppRadius.pill),
              ),
              child: Center(
                child: Text(
                  cluster.count.toString(),
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: AppTypography.micro.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                    height: 1,
                  ),
                ),
              ),
            ),
          );

    return Positioned(
      left: left,
      top: cluster.count == 1 ? trackY - AppSpacing.micro : top,
      child: marker,
    );
  }

  List<_TimelineTaskCluster> _clusterTasks(
      double trackStart, double trackWidth) {
    final orderedEntries = <CalendarScheduleEntry>[
      for (final task in tasks) CalendarScheduleEntry.personal(task),
      for (final task in sharedTasks) CalendarScheduleEntry.shared(task),
    ]..sort(
        (a, b) => _taskX(a, trackStart, trackWidth)
            .compareTo(_taskX(b, trackStart, trackWidth)),
      );
    final clusters = <_TimelineTaskCluster>[];

    for (final entry in orderedEntries) {
      final position = _taskX(entry, trackStart, trackWidth);
      final previous = clusters.isEmpty ? null : clusters.last;
      if (previous != null) {
        final nextMarkerWidth = _timelineClusterMarkerWidth(previous.count + 1);
        final minimumDistance =
            (nextMarkerWidth + AppSpacing.xs2) / 2 + AppSpacing.micro;
        if (position - previous.centerX <= minimumDistance) {
          previous.add(entry, position);
          continue;
        }
      }
      clusters.add(_TimelineTaskCluster(entry, position));
    }

    return clusters;
  }

  static double _trackX(double fraction, double start, double width) =>
      start + width * fraction;

  static double _taskX(
    CalendarScheduleEntry entry,
    double start,
    double width,
  ) {
    final local = entry.dueAt;
    final minuteOfDay = local.hour * 60 + local.minute;
    return start + width * (minuteOfDay / 1440);
  }

  static double _labelLeft(
    int hour,
    double width,
    double start,
    double trackWidth,
  ) {
    if (hour == 0) return 0;
    if (hour == 24) return width - _labelWidth;
    return _trackX(hour / 24, start, trackWidth) - _labelWidth / 2;
  }

  static TextAlign _labelAlignment(int hour) => switch (hour) {
        0 => TextAlign.left,
        24 => TextAlign.right,
        _ => TextAlign.center,
      };

  static Color _taskColor(
    CalendarScheduleEntry entry,
    DateTime now,
    AppColorsExtension colors,
  ) {
    if (entry.isCompleted) return colors.success;
    if (entry.dueAt.isBefore(now)) return colors.error;
    return colors.primary;
  }
}

class _TimelineTaskCluster {
  _TimelineTaskCluster(CalendarScheduleEntry entry, this.centerX)
      : entries = [entry];

  final List<CalendarScheduleEntry> entries;
  double centerX;

  int get count => entries.length;
  double get markerWidth => _timelineClusterMarkerWidth(count);

  void add(CalendarScheduleEntry entry, double position) {
    centerX = (centerX * count + position) / (count + 1);
    entries.add(entry);
  }
}

double _timelineClusterMarkerWidth(int count) {
  if (count < 10) return AppSpacing.md3;
  if (count < 100) return AppSpacing.md4;
  return AppSpacing.lg;
}
