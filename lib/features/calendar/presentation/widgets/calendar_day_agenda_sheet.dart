import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/models/calendar_schedule_entry.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_date_math.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalendarDayAgendaResult {
  const CalendarDayAgendaResult.openTask(this.task)
      : sharedTask = null,
        createAt = null;
  const CalendarDayAgendaResult.openSharedTask(this.sharedTask)
      : task = null,
        createAt = null;
  const CalendarDayAgendaResult.createTaskAt(this.createAt)
      : task = null,
        sharedTask = null;

  final Task? task;
  final SharedTask? sharedTask;
  final DateTime? createAt;
}

class CalendarDayAgendaSheet extends StatefulWidget {
  const CalendarDayAgendaSheet({
    super.key,
    required this.date,
    required this.now,
    required this.tasks,
    this.sharedTasks = const [],
    required this.canCreateTask,
  });

  static ValueKey<String> hourKey(int hour) =>
      ValueKey('calendar-agenda-hour-$hour');
  static ValueKey<String> addTaskKey(int hour) =>
      ValueKey('calendar-agenda-add-$hour');
  static ValueKey<String> taskKey(String taskId) =>
      ValueKey('calendar-agenda-task-$taskId');

  final DateTime date;
  final DateTime now;
  final List<Task> tasks;
  final List<SharedTask> sharedTasks;
  final bool canCreateTask;

  @override
  State<CalendarDayAgendaSheet> createState() => _CalendarDayAgendaSheetState();
}

class _CalendarDayAgendaSheetState extends State<CalendarDayAgendaSheet> {
  final _scrollController = ScrollController();
  late final List<GlobalKey> _hourKeys;
  late final Map<int, List<CalendarScheduleEntry>> _entriesByHour;

  @override
  void initState() {
    super.initState();
    _hourKeys = List.generate(24, (_) => GlobalKey());
    final entries = <CalendarScheduleEntry>[
      for (final task in widget.tasks) CalendarScheduleEntry.personal(task),
      for (final task in widget.sharedTasks) CalendarScheduleEntry.shared(task),
    ];
    _entriesByHour = {
      for (var hour = 0; hour < 24; hour++)
        hour: entries.where((entry) {
          final localDueAt = entry.dueAt;
          return isSameDay(localDueAt, widget.date) && localDueAt.hour == hour;
        }).toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt)),
    };
    if (isSameDay(widget.date, widget.now)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        final currentHourContext = _hourKeys[widget.now.hour].currentContext;
        if (currentHourContext == null) return;
        Scrollable.ensureVisible(
          currentHourContext,
          alignment: 0.22,
          duration: AppMotion.fast,
          curve: AppMotion.standard,
        );
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final dateLabel = DateFormat.MMMEd(localeTag).format(widget.date);

    return AppBottomSheetScaffold(
      height: MediaQuery.sizeOf(context).height * 0.84,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.sm,
          AppSpacing.pageHorizontal,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.calendarAgendaTitle(dateLabel),
              style: AppTypography.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(
                  AppIcons.schedule,
                  size: AppSpacing.md,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.xs2),
                Text(
                  l10n.calendarTaskCount(
                    widget.tasks.length + widget.sharedTasks.length,
                  ),
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.calendarAgendaHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: [
                    for (var hour = 0; hour < 24; hour++)
                      _buildHour(
                        context,
                        hour,
                        localeTag: localeTag,
                        colors: colors,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHour(
    BuildContext context,
    int hour, {
    required String localeTag,
    required AppColorsExtension colors,
  }) {
    final l10n = context.l10n;
    final isCurrentHour =
        isSameDay(widget.date, widget.now) && widget.now.hour == hour;
    final entries = _entriesByHour[hour]!;
    final hourDate = DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day,
      hour,
    );
    final hourLabel = '${hour.toString().padLeft(2, '0')}:00';

    return KeyedSubtree(
      key: _hourKeys[hour],
      child: Padding(
        key: CalendarDayAgendaSheet.hourKey(hour),
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: AppSpacing.xl + AppSpacing.md,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hourLabel,
                      maxLines: 1,
                      softWrap: false,
                      style: AppTypography.caption.copyWith(
                        color: isCurrentHour
                            ? colors.primary
                            : colors.textTertiary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        fontWeight:
                            isCurrentHour ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    if (isCurrentHour) ...[
                      const SizedBox(height: AppSpacing.xs2),
                      Text(
                        l10n.calendarAgendaNow,
                        maxLines: 1,
                        softWrap: false,
                        style: AppTypography.micro.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in entries)
                    _AgendaEntryRow(
                      key: CalendarDayAgendaSheet.taskKey(entry.id),
                      entry: entry,
                      now: widget.now,
                      localeTag: localeTag,
                      onTap: () => Navigator.of(context).pop(
                        entry.task != null
                            ? CalendarDayAgendaResult.openTask(entry.task!)
                            : CalendarDayAgendaResult.openSharedTask(
                                entry.sharedTask!,
                              ),
                      ),
                    ),
                  if (widget.canCreateTask)
                    _AddTaskSlot(
                      key: CalendarDayAgendaSheet.addTaskKey(hour),
                      label: l10n.calendarAgendaAddAt(hourLabel),
                      onTap: () => Navigator.of(context).pop(
                        CalendarDayAgendaResult.createTaskAt(hourDate),
                      ),
                      colors: colors,
                    )
                  else if (entries.isEmpty)
                    SizedBox(
                      height: AppSpacing.xl,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: AppSpacing.micro / 2,
                          color: colors.borderSubtle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgendaEntryRow extends StatelessWidget {
  const _AgendaEntryRow({
    super.key,
    required this.entry,
    required this.now,
    required this.localeTag,
    required this.onTap,
  });

  final CalendarScheduleEntry entry;
  final DateTime now;
  final String localeTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final markerColor = entry.isCompleted
        ? colors.success
        : entry.dueAt.isBefore(now)
            ? colors.error
            : colors.primary;
    final timeLabel = DateFormat.Hm(localeTag).format(entry.dueAt);
    final spaceName = entry.spaceName?.trim();

    return AppPressableSurface(
      onPressed: onTap,
      semanticLabel: [
        context.l10n.calendarAgendaTaskAt(entry.title, timeLabel),
        if (spaceName != null && spaceName.isNotEmpty) spaceName,
      ].join(', '),
      customBorder: AppShapes.smoothRect(AppRadius.sm),
      constraints: const BoxConstraints(minHeight: AppSpacing.xxl),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Container(
            width: AppSpacing.micro,
            height: AppSpacing.lg,
            decoration: ShapeDecoration(
              color: markerColor,
              shape: const StadiumBorder(),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: entry.isShared
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMedium.copyWith(
                          color: entry.isCompleted
                              ? colors.textTertiary
                              : colors.textPrimary,
                          decoration: entry.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      Text(
                        spaceName == null || spaceName.isEmpty
                            ? context.l10n.sharedPoolUnknownSpace
                            : spaceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  )
                : Text(
                    entry.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium.copyWith(
                      color: entry.isCompleted
                          ? colors.textTertiary
                          : colors.textPrimary,
                      decoration:
                          entry.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            timeLabel,
            style: AppTypography.caption.copyWith(
              color: colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTaskSlot extends StatelessWidget {
  const _AddTaskSlot({
    super.key,
    required this.label,
    required this.onTap,
    required this.colors,
  });

  final String label;
  final VoidCallback onTap;
  final AppColorsExtension colors;

  @override
  Widget build(BuildContext context) {
    return AppPressableSurface(
      onPressed: onTap,
      tooltip: label,
      semanticLabel: label,
      customBorder: AppShapes.smoothRect(AppRadius.xs),
      constraints: const BoxConstraints(minHeight: AppSpacing.xxl),
      alignment: Alignment.centerLeft,
      child: SizedBox(
        height: AppSpacing.xl2,
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: AppSpacing.micro / 2,
                color: colors.borderSubtle,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              AppIcons.add,
              size: AppSpacing.md,
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
