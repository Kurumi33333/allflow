import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_section_head.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/app_diff_task_list_motion.dart';
import 'package:allflow/shared/widgets/app_motion_reveal.dart';
import 'package:flutter/material.dart';

class InboxTasksSection extends StatefulWidget {
  const InboxTasksSection({
    super.key,
    required this.pending,
    required this.completed,
    required this.now,
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.onTaskDelete,
    this.horizontalInset = AppSpacing.none,
  });

  final List<Task> pending;
  final List<Task> completed;
  final DateTime now;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task, Offset checkboxCenter) onTaskComplete;
  final void Function(Task task) onTaskDelete;
  final double horizontalInset;

  @override
  State<InboxTasksSection> createState() => _InboxTasksSectionState();
}

class _InboxTasksSectionState extends State<InboxTasksSection> {
  bool _showCompleted = true;
  bool _pendingHasOutgoing = false;
  bool _completedHasOutgoing = false;
  int _visibleCount = InboxPageTokens.completedPageSize;
  final _pendingOutgoingTasks = <Task>[];
  final _completedOutgoingTasks = <Task>[];

  void _toggleCompleted() {
    setState(() {
      _showCompleted = !_showCompleted;
      if (!_showCompleted) {
        _visibleCount = InboxPageTokens.completedPageSize;
      }
    });
  }

  void _handleCompleteTap(Task task, Offset checkboxCenter) {
    // 已完成 → 取消勾选：立即生效。
    if (task.isCompleted) {
      if (!AppMotion.reduced(context)) {
        setState(() {
          if (_completedOutgoingTasks.every((item) => item.id != task.id)) {
            _completedOutgoingTasks.add(task);
          }
        });
      }
      widget.onTaskComplete(task, checkboxCenter);
      return;
    }

    if (!AppMotion.reduced(context)) {
      setState(() {
        if (_pendingOutgoingTasks.every((item) => item.id != task.id)) {
          _pendingOutgoingTasks.add(task);
        }
      });
    }
    widget.onTaskComplete(task, checkboxCenter);
  }

  void _removePendingOutgoing(Task task) {
    if (_pendingOutgoingTasks.every((item) => item.id != task.id)) return;
    setState(() {
      _pendingOutgoingTasks.removeWhere((item) => item.id == task.id);
    });
  }

  void _removeCompletedOutgoing(Task task) {
    if (_completedOutgoingTasks.every((item) => item.id != task.id)) return;
    setState(() {
      _completedOutgoingTasks.removeWhere((item) => item.id == task.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final completedAll = widget.completed;
    final visibleEnd = _visibleCount.clamp(0, completedAll.length);
    final hasMore = completedAll.length > visibleEnd;
    final completedVisible = completedAll.take(visibleEnd).toList();
    final showPendingSection = widget.pending.isNotEmpty ||
        _pendingHasOutgoing ||
        _pendingOutgoingTasks.isNotEmpty;
    final showCompletedSection = completedAll.isNotEmpty ||
        _completedHasOutgoing ||
        _completedOutgoingTasks.isNotEmpty;

    return SliverMainAxisGroup(
      slivers: [
        if (showPendingSection) ...[
          SliverToBoxAdapter(
            child: AppDiffTaskListMotion<Task>(
              key: const ValueKey('pending-diff-list'),
              items: widget.pending,
              outgoingItems: _pendingOutgoingTasks,
              itemKey: (task) => task.id,
              onOutgoingChanged: (hasOutgoing) {
                if (_pendingHasOutgoing == hasOutgoing) return;
                setState(() => _pendingHasOutgoing = hasOutgoing);
              },
              onOutgoingComplete: _removePendingOutgoing,
              builder: (context, task) {
                return RepaintBoundary(
                  child: _InboxPendingRow(
                    task: task,
                    now: widget.now,
                    onTap: () => widget.onTaskOpen(task),
                    onCompleteTap: (center) => _handleCompleteTap(task, center),
                    onDelete: () => widget.onTaskDelete(task),
                    horizontalInset: widget.horizontalInset,
                  ),
                );
              },
            ),
          ),
          if (showCompletedSection)
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md3)),
        ],
        if (showCompletedSection) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.horizontalInset + AppSpacing.xs2,
              ),
              child: InboxSectionHead(
                title: '已完成',
                titleStyle: (Theme.of(context).textTheme.titleLarge ??
                        AppTypography.titleLarge)
                    .copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                ),
                trailingWidget: _CompletedSectionToggle(
                  count: completedAll.length,
                  isExpanded: _showCompleted,
                  onTap: _toggleCompleted,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: AppMotionReveal(
              visible: _showCompleted,
              child: const SizedBox(height: AppSpacing.sm),
            ),
          ),
          SliverToBoxAdapter(
            child: AppMotionReveal(
              visible: _showCompleted,
              child: AppDiffTaskListMotion<Task>(
                key: const ValueKey('completed-diff-list'),
                items: completedVisible,
                outgoingItems: _completedOutgoingTasks,
                itemKey: (task) => task.id,
                onOutgoingChanged: (hasOutgoing) {
                  if (_completedHasOutgoing == hasOutgoing) return;
                  setState(() => _completedHasOutgoing = hasOutgoing);
                },
                onOutgoingComplete: _removeCompletedOutgoing,
                builder: (context, task) {
                  return RepaintBoundary(
                    child: _InboxCompletedRow(
                      task: task,
                      onTap: () => widget.onTaskOpen(task),
                      onCompleteTap: (center) =>
                          _handleCompleteTap(task, center),
                      onDelete: () => widget.onTaskDelete(task),
                      horizontalInset: widget.horizontalInset,
                    ),
                  );
                },
              ),
            ),
          ),
          if (_showCompleted && hasMore)
            SliverToBoxAdapter(
              child: _LoadMoreButton(
                onTap: () => setState(() {
                  _visibleCount += InboxPageTokens.completedLoadMoreStep;
                }),
              ),
            ),
        ],
      ],
    );
  }
}

class _InboxPendingRow extends StatelessWidget {
  const _InboxPendingRow({
    required this.task,
    required this.now,
    required this.onTap,
    required this.onCompleteTap,
    required this.onDelete,
    required this.horizontalInset,
  });

  final Task task;
  final DateTime now;
  final VoidCallback onTap;
  final void Function(Offset checkboxCenter) onCompleteTap;
  final VoidCallback onDelete;
  final double horizontalInset;

  @override
  Widget build(BuildContext context) {
    final timeMeta = _buildPendingTimeMeta(task, now);

    return AppSlidableTaskRow(
      taskId: task.id,
      completed: false,
      onCompleteToggle: () => onCompleteTap(Offset.zero),
      onEdit: onTap,
      onDelete: onDelete,
      horizontalSurfaceInset: horizontalInset,
      child: InboxTaskRow(
        title: task.title,
        timeLabel: timeMeta.label,
        onTap: onTap,
        onCheckboxTap: onCompleteTap,
        timeColor: timeMeta.color,
        isCollaborative: task.isCollaborative,
        isOverdue: timeMeta.isOverdue,
        isImportant: task.isImportant,
        checkbox: const InboxTaskCheckbox(checked: false),
      ),
    );
  }
}

class _InboxCompletedRow extends StatelessWidget {
  const _InboxCompletedRow({
    required this.task,
    required this.onTap,
    required this.onCompleteTap,
    required this.onDelete,
    required this.horizontalInset,
  });

  final Task task;
  final VoidCallback onTap;
  final void Function(Offset checkboxCenter) onCompleteTap;
  final VoidCallback onDelete;
  final double horizontalInset;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return AppSlidableTaskRow(
      taskId: task.id,
      completed: true,
      onCompleteToggle: () => onCompleteTap(Offset.zero),
      onEdit: onTap,
      onDelete: onDelete,
      surfaceStyle: AppSlidableSurfaceStyle.divider,
      horizontalSurfaceInset: horizontalInset,
      child: InboxTaskRow(
        title: task.title,
        timeLabel: formatTaskSubtitle(task.dueAt),
        onTap: onTap,
        onCheckboxTap: onCompleteTap,
        isCollaborative: task.isCollaborative,
        isImportant: task.isImportant,
        metaBadgeMuted: true,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs2,
          vertical: AppSpacing.sm,
        ),
        checkboxSemanticLabel: '标记为未完成',
        titleStyle: (textTheme.titleLarge ?? AppTypography.titleLarge).copyWith(
          fontSize:
              ((textTheme.titleLarge ?? AppTypography.titleLarge).fontSize ??
                      AppTypography.titleLarge.fontSize!) +
                  1,
          color: isDark
              ? AppColors.darkTextSecondary
              : AppColors.completedText.withValues(
                  alpha: InboxPageTokens.completedTitleAlpha,
                ),
          fontWeight: FontWeight.w500,
        ),
        timeColor: isDark
            ? AppColors.darkTextTertiary
            : AppColors.completedMeta.withValues(
                alpha: InboxPageTokens.completedTimeAlpha,
              ),
        checkbox: const InboxTaskCheckbox(
          checked: true,
          borderColor: AppColors.completedIcon,
          fillColor: AppColors.completedIcon,
          checkColor: Colors.white,
        ),
      ),
    );
  }
}

class _CompletedSectionToggle extends StatelessWidget {
  const _CompletedSectionToggle({
    required this.count,
    required this.isExpanded,
    required this.onTap,
  });

  final int count;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return AppPressableSurface(
      onPressed: onTap,
      semanticLabel: isExpanded ? '收起已完成任务' : '展开已完成任务',
      clipBehavior: Clip.none,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.none,
        vertical: AppSpacing.none,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style:
                (textTheme.titleMedium ?? AppTypography.titleMedium).copyWith(
              color:
                  isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: AppSpacing.micro),
          Icon(
            isExpanded
                ? AppIcons.keyboard_arrow_up
                : AppIcons.keyboard_arrow_down,
            size: AppSpacing.md2,
            color:
                isDark ? AppColors.darkTextTertiary : AppColors.completedArrow,
          ),
        ],
      ),
    );
  }
}

_PendingTimeMeta _buildPendingTimeMeta(Task task, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final dueDay = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);

  if (dueDay.isBefore(today)) {
    return _PendingTimeMeta(
      label: formatTaskSubtitle(task.dueAt),
      color:
          AppColors.error.withValues(alpha: InboxPageTokens.overdueAccentAlpha),
      isOverdue: true,
    );
  }
  if (dueDay == today || dueDay == tomorrow) {
    return _PendingTimeMeta(
      label: formatTaskSubtitle(task.dueAt, now: now),
      color: AppColors.primary,
      isOverdue: false,
    );
  }
  return _PendingTimeMeta(
    label: formatTaskSubtitle(task.dueAt),
    color: AppColors.primary,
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

class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Center(
        child: AppPressableSurface(
          onPressed: onTap,
          semanticLabel: '查看更多已完成任务',
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            '查看更多',
            style:
                (textTheme.titleMedium ?? AppTypography.titleMedium).copyWith(
              color:
                  isDark ? AppColors.darkTextTertiary : AppColors.completedMeta,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
