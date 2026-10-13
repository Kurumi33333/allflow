import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';

class EditTaskScheduleSection extends StatelessWidget {
  const EditTaskScheduleSection({
    super.key,
    required this.isDark,
    required this.dueAt,
    this.isCompleted = false,
    required this.reminderLeadMinutes,
    required this.recurrenceRule,
    required this.onSetDeadlineDay,
    this.category,
    this.onPickCategory,
    required this.onPickDeadline,
    required this.onPickReminders,
    required this.onPickRecurrence,
    this.showRecurrencePicker = true,
  });

  final bool isDark;
  final DateTime dueAt;
  final bool isCompleted;
  final List<int> reminderLeadMinutes;
  final TaskRecurrenceRule? recurrenceRule;
  final ValueChanged<DateTime> onSetDeadlineDay;
  final TaskCategory? category;
  final ValueChanged<TaskCategory>? onPickCategory;
  final VoidCallback onPickDeadline;
  final VoidCallback onPickReminders;
  final VoidCallback onPickRecurrence;
  final bool showRecurrencePicker;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final isOverdue = !isCompleted && dueAt.isBefore(now);
    final deadlineLabel = '截止时间，${formatTaskSubtitle(dueAt)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.cardPadding,
            AppSpacing.cardPadding,
            AppSpacing.cardPadding,
            AppSpacing.xs,
          ),
          child: Text(
            '安排',
            style: AppTypography.titleLarge.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
        ),
        AppPressableSurface(
          onPressed: onPickDeadline,
          semanticLabel: isOverdue ? '$deadlineLabel，已逾期' : deadlineLabel,
          customBorder: AppShapes.smoothRect(AppRadius.card),
          constraints: const BoxConstraints(
            minHeight: AppActionTokens.editTaskControlMinHeight + 20,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPadding,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Icon(
                AppIcons.calendar_today_outlined,
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.editTaskDeadline,
                          style: AppTypography.labelBold.copyWith(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                          ),
                        ),
                        if (isOverdue) ...[
                          const SizedBox(width: AppSpacing.xs),
                          AppMetaBadge.overdue(),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      formatTaskSubtitle(dueAt),
                      style: AppTypography.headlineMedium.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                AppIcons.chevron_right,
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
                size: 20,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.cardPadding,
            AppSpacing.xs,
            AppSpacing.cardPadding,
            AppSpacing.md,
          ),
          child: Wrap(
            spacing: AppSpacing.sm,
            children: [
              _QuickDeadlineDayButton(
                key: const Key('edit-task-quick-date-today'),
                isDark: isDark,
                label: l10n.commonToday,
                selected: _isSameDay(dueAt, today),
                onPressed: () => onSetDeadlineDay(today),
              ),
              _QuickDeadlineDayButton(
                key: const Key('edit-task-quick-date-tomorrow'),
                isDark: isDark,
                label: l10n.commonTomorrow,
                selected: _isSameDay(dueAt, tomorrow),
                onPressed: () => onSetDeadlineDay(tomorrow),
              ),
            ],
          ),
        ),
        EditTaskDivider(isDark: isDark),
        if (category case final category?) ...[
          EditTaskRow(
            isDark: isDark,
            icon: AppTaskCategoryTokens.icon(category.key),
            label: '任务分类',
            value: category.name,
            onTap: () => onPickCategory?.call(category),
          ),
          EditTaskDivider(isDark: isDark),
        ],
        EditTaskRow(
          isDark: isDark,
          icon: AppIcons.notifications_outlined,
          label: l10n.editTaskReminders,
          value: _reminderSummary(),
          onTap: onPickReminders,
        ),
        if (showRecurrencePicker) ...[
          EditTaskDivider(isDark: isDark),
          EditTaskRow(
            isDark: isDark,
            icon: AppIcons.restart_alt_outlined,
            label: '重复',
            value: recurrenceRule?.label ?? '不重复',
            onTap: onPickRecurrence,
          ),
        ],
      ],
    );
  }

  bool _isSameDay(DateTime left, DateTime right) =>
      left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;

  String _reminderSummary() {
    if (reminderLeadMinutes.isEmpty) return '未设置';
    return reminderLeadMinutes.map(formatReminderLead).join('、');
  }
}

class _QuickDeadlineDayButton extends StatelessWidget {
  const _QuickDeadlineDayButton({
    super.key,
    required this.isDark,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final bool isDark;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = selected
        ? (isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight)
        : (isDark
            ? AppColors.darkSurfaceSecondary
            : AppColors.surfaceSecondary);
    final foregroundColor = selected
        ? (isDark ? AppColors.darkPrimary : AppColors.primary)
        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);

    return AppPressableSurface(
      onPressed: onPressed,
      selected: selected,
      semanticLabel: '$label，快速设置截止日期',
      customBorder: AppShapes.smoothRect(AppRadius.chip),
      widthFactor: 1,
      backgroundColor: backgroundColor,
      constraints: const BoxConstraints(
        minHeight: AppActionTokens.editTaskControlMinHeight,
      ),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            AppIcons.calendar_today_outlined,
            size: 16,
            color: foregroundColor,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.labelBold.copyWith(color: foregroundColor),
          ),
        ],
      ),
    );
  }
}
