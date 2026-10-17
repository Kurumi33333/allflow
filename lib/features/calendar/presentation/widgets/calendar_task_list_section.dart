import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/models/calendar_schedule_entry.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_completed_section.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:flutter/material.dart';

class CalendarTaskListSection extends StatelessWidget {
  const CalendarTaskListSection({
    super.key,
    required this.tasks,
    required this.now,
    required this.onTaskTap,
    required this.onTaskCompleteTap,
    required this.onTaskDelete,
    this.sharedTasks = const [],
    this.onSharedTaskTap,
    this.onTaskSendToSpace,
    this.onTaskReschedule,
    this.onChecklistItemToggle,
    this.categoryAnalyzingTaskIds = const {},
    this.horizontalInset = AppSpacing.none,
    this.bottomPadding = AppSpacing.none,
    this.searchQuery = '',
  });

  final List<Task> tasks;
  final DateTime now;
  final void Function(Task task) onTaskTap;
  final void Function(Task task, Offset checkboxCenter) onTaskCompleteTap;
  final void Function(Task task) onTaskDelete;
  final List<SharedTask> sharedTasks;
  final void Function(SharedTask task)? onSharedTaskTap;
  final void Function(Task task)? onTaskSendToSpace;
  final void Function(Task task)? onTaskReschedule;
  final Future<void> Function(Task task, String itemId)? onChecklistItemToggle;
  final Set<String> categoryAnalyzingTaskIds;
  final double horizontalInset;
  final double bottomPadding;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    return AppSlidableActionScope(
      child: CustomScrollView(
        primary: false,
        slivers: [
          CalendarTaskListSliver(
            tasks: tasks,
            now: now,
            onTaskTap: onTaskTap,
            onTaskCompleteTap: onTaskCompleteTap,
            onTaskDelete: onTaskDelete,
            sharedTasks: sharedTasks,
            onSharedTaskTap: onSharedTaskTap,
            onTaskSendToSpace: onTaskSendToSpace,
            onTaskReschedule: onTaskReschedule,
            onChecklistItemToggle: onChecklistItemToggle,
            categoryAnalyzingTaskIds: categoryAnalyzingTaskIds,
            horizontalInset: horizontalInset,
            bottomPadding: bottomPadding,
            searchQuery: searchQuery,
          ),
        ],
      ),
    );
  }
}

class CalendarTaskListSliver extends StatelessWidget {
  const CalendarTaskListSliver({
    super.key,
    required this.tasks,
    required this.now,
    required this.onTaskTap,
    required this.onTaskCompleteTap,
    required this.onTaskDelete,
    this.sharedTasks = const [],
    this.onSharedTaskTap,
    this.onTaskSendToSpace,
    this.onTaskReschedule,
    this.onChecklistItemToggle,
    this.categoryAnalyzingTaskIds = const {},
    this.horizontalInset = AppSpacing.none,
    this.bottomPadding = AppSpacing.none,
    this.searchQuery = '',
  });

  final List<Task> tasks;
  final DateTime now;
  final void Function(Task task) onTaskTap;
  final void Function(Task task, Offset checkboxCenter) onTaskCompleteTap;
  final void Function(Task task) onTaskDelete;
  final List<SharedTask> sharedTasks;
  final void Function(SharedTask task)? onSharedTaskTap;
  final void Function(Task task)? onTaskSendToSpace;
  final void Function(Task task)? onTaskReschedule;
  final Future<void> Function(Task task, String itemId)? onChecklistItemToggle;
  final Set<String> categoryAnalyzingTaskIds;
  final double horizontalInset;
  final double bottomPadding;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    final pending = <CalendarScheduleEntry>[];
    final completed = <CalendarScheduleEntry>[];
    final orderedEntries = <CalendarScheduleEntry>[
      for (final task in tasks) CalendarScheduleEntry.personal(task),
      for (final task in sharedTasks) CalendarScheduleEntry.shared(task),
    ]..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    for (final entry in orderedEntries) {
      (entry.isCompleted ? completed : pending).add(entry);
    }
    final colors = AppColors.of(context);
    final groupShape = AppShapes.smoothRect(AppSpacing.lg);
    final itemCount = pending.length +
        (pending.isNotEmpty && completed.isNotEmpty ? 1 : 0) +
        completed.length;
    // Rows sit inside one inset-grouped card, so they span the card edge to
    // edge and the card itself carries the page inset.
    const rowInset = AppSpacing.none;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        horizontalInset,
        AppSpacing.none,
        horizontalInset,
        bottomPadding,
      ),
      sliver: SliverToBoxAdapter(
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.surfaceRaised,
            shape: groupShape,
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: groupShape),
            child: Column(
              children: [
                for (var index = 0; index < itemCount; index++)
                  _buildItem(context, index, pending, completed, rowInset),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    int index,
    List<CalendarScheduleEntry> pending,
    List<CalendarScheduleEntry> completed,
    double horizontalInset,
  ) {
    if (index < pending.length) {
      final entry = pending[index];
      final task = entry.task;
      if (task == null) {
        return _CalendarSharedTaskRow(
          entry: entry,
          now: now,
          horizontalInset: horizontalInset,
          showBottomDivider: index < pending.length - 1 || completed.isNotEmpty,
          onTap: onSharedTaskTap == null
              ? null
              : () => onSharedTaskTap!(entry.sharedTask!),
        );
      }
      final meta = _buildPendingTimeMeta(
        task,
        now,
        AppColors.of(context).primary,
      );
      return AppSlidableTaskRow(
        taskId: task.id,
        completed: false,
        onCompleteToggle: () => onTaskCompleteTap(task, Offset.zero),
        onEdit: () => onTaskTap(task),
        onDelete: () => onTaskDelete(task),
        onSendToSpace:
            onTaskSendToSpace == null ? null : () => onTaskSendToSpace!(task),
        onReschedule:
            onTaskReschedule == null ? null : () => onTaskReschedule!(task),
        surfaceStyle: AppSlidableSurfaceStyle.divider,
        horizontalSurfaceInset: horizontalInset,
        showBottomDivider: index < pending.length - 1 || completed.isNotEmpty,
        child: InboxTaskRow(
          title: task.title,
          timeLabel: meta.label,
          onTap: () => onTaskTap(task),
          onCheckboxTap: (center) => onTaskCompleteTap(task, center),
          timeColor: meta.color,
          isCollaborative: task.isCollaborative,
          isOverdue: meta.isOverdue,
          isImportant: task.isImportant,
          checklistCompletedCount: task.checklistCompletedCount,
          checklistTotalCount: task.checklistTotalCount,
          checklistItems: task.checklistItems,
          onChecklistItemToggle: onChecklistItemToggle == null
              ? null
              : (itemId) => onChecklistItemToggle!(task, itemId),
          categoryKey: TaskCategoryPresets.categoryForTask(task).key,
          categoryName: TaskCategoryPresets.categoryForTask(task).name,
          categoryAnalyzing: categoryAnalyzingTaskIds.contains(task.id),
          searchQuery: searchQuery,
          checkbox: const InboxTaskCheckbox(checked: false),
        ),
      );
    }
    if (pending.isNotEmpty && completed.isNotEmpty && index == pending.length) {
      return const SizedBox.shrink();
    }
    final completedIndex = index -
        pending.length -
        (pending.isNotEmpty && completed.isNotEmpty ? 1 : 0);
    final entry = completed[completedIndex];
    final task = entry.task;
    if (task == null) {
      return _CalendarSharedTaskRow(
        entry: entry,
        now: now,
        horizontalInset: horizontalInset,
        showBottomDivider: completedIndex < completed.length - 1,
        onTap: onSharedTaskTap == null
            ? null
            : () => onSharedTaskTap!(entry.sharedTask!),
      );
    }
    return InboxCompletedRow(
      task: task,
      onTap: () => onTaskTap(task),
      onCompleteTap: (center) => onTaskCompleteTap(task, center),
      onDelete: () => onTaskDelete(task),
      horizontalInset: horizontalInset,
      categoryAnalyzing: categoryAnalyzingTaskIds.contains(task.id),
      searchQuery: searchQuery,
      showBottomDivider: completedIndex < completed.length - 1,
    );
  }
}

class _CalendarSharedTaskRow extends StatelessWidget {
  const _CalendarSharedTaskRow({
    required this.entry,
    required this.now,
    required this.horizontalInset,
    required this.showBottomDivider,
    required this.onTap,
  });

  final CalendarScheduleEntry entry;
  final DateTime now;
  final double horizontalInset;
  final bool showBottomDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final task = entry.sharedTask!;
    final spaceName = task.spaceName.trim().isEmpty
        ? context.l10n.sharedPoolUnknownSpace
        : task.spaceName;
    final timeLabel = formatTaskListTime(entry.dueAt, now: now);
    final textColor =
        entry.isCompleted ? colors.textTertiary : colors.textPrimary;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalInset),
      child: Column(
        children: [
          AppPressableSurface(
            onPressed: onTap,
            semanticLabel:
                '${entry.title}, ${context.l10n.sharedPoolFilterMine}, $spaceName, $timeLabel',
            customBorder: AppShapes.smoothRect(AppRadius.sm),
            constraints: const BoxConstraints(minHeight: AppSpacing.xxl),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                AppIconBadge(
                  icon: AppIcons.groups_outlined,
                  backgroundColor: colors.primary.withValues(alpha: 0.12),
                  iconColor: colors.primary,
                  shape: AppIconBadgeShape.circle,
                  size: AppSpacing.xl,
                  iconSize: AppSpacing.sm,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMedium.copyWith(
                          color: textColor,
                          decoration: entry.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs2),
                      Text(
                        '$spaceName · $timeLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  AppIcons.chevron_right,
                  size: AppSpacing.md,
                  color: colors.textTertiary,
                ),
              ],
            ),
          ),
          if (showBottomDivider)
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.xl,
                top: AppSpacing.xs2,
              ),
              child: Divider(
                height: 1,
                thickness: 0.5,
                color: colors.borderSubtle,
              ),
            ),
        ],
      ),
    );
  }
}

_PendingTimeMeta _buildPendingTimeMeta(
  Task task,
  DateTime now,
  Color primary,
) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final dueDay = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);

  if (dueDay.isBefore(today)) {
    return _PendingTimeMeta(
      label: formatTaskListTime(task.dueAt, now: now),
      color: AppColors.error,
      isOverdue: true,
    );
  }
  if (dueDay == today || dueDay == tomorrow) {
    return _PendingTimeMeta(
      label: formatTaskListTime(task.dueAt, now: now),
      color: primary,
      isOverdue: false,
    );
  }
  return _PendingTimeMeta(
    label: formatTaskListTime(task.dueAt, now: now),
    color: primary,
    isOverdue: false,
  );
}

class _PendingTimeMeta {
  const _PendingTimeMeta({
    required this.label,
    required this.color,
    required this.isOverdue,
  });

  final String label;
  final Color color;
  final bool isOverdue;
}
