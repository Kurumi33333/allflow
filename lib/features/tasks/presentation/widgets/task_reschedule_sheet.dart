import 'package:allflow/shared/widgets/app_date_time_picker.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

Future<void> rescheduleTaskWithPicker({
  required BuildContext context,
  required WidgetRef ref,
  required Task task,
  required DateTime now,
}) async {
  final dueAt = await showTaskRescheduleDatePicker(
    context: context,
    taskTitle: task.title,
    dueAt: task.dueAt,
    now: now,
  );
  if (dueAt == null ||
      dueAt.isAtSameMomentAs(task.dueAt.toLocal()) ||
      !context.mounted) {
    return;
  }

  try {
    await ref.read(taskActionsProvider.notifier).rescheduleTask(task, dueAt);
    if (context.mounted) {
      showAppFeedbackSnackBar(context, context.l10n.taskRescheduleSuccess);
    }
  } catch (_) {
    if (context.mounted) {
      showAppFeedbackSnackBar(context, context.l10n.authUnknownError);
    }
  }
}

Future<DateTime?> showTaskRescheduleDatePicker({
  required BuildContext context,
  required String taskTitle,
  required DateTime dueAt,
  required DateTime now,
}) async {
  final localDueAt = dueAt.toLocal();
  final localNow = now.toLocal();
  final today = DateTime(localNow.year, localNow.month, localNow.day);
  final selectedDay = await showAppBottomSheet<DateTime>(
    context: context,
    builder: (sheetContext) => _TaskRescheduleSheet(
      taskTitle: taskTitle,
      dueAt: localDueAt,
      today: today,
      onDateSelected: (date) => Navigator.of(sheetContext).pop(date),
      onChooseDate: () async {
        final selected = await showAppDateTimePicker(
          context: sheetContext,
          mode: AppDateTimePickerMode.date,
          initial: DateTime(localDueAt.year, localDueAt.month, localDueAt.day),
          title: context.l10n.taskRescheduleChooseDate,
        );
        if (selected != null && sheetContext.mounted) {
          Navigator.of(sheetContext).pop(selected);
        }
      },
    ),
  );
  if (selectedDay == null) return null;

  return DateTime(
    selectedDay.year,
    selectedDay.month,
    selectedDay.day,
    localDueAt.hour,
    localDueAt.minute,
    localDueAt.second,
    localDueAt.millisecond,
    localDueAt.microsecond,
  );
}

class _TaskRescheduleSheet extends StatelessWidget {
  const _TaskRescheduleSheet({
    required this.taskTitle,
    required this.dueAt,
    required this.today,
    required this.onDateSelected,
    required this.onChooseDate,
  });

  final String taskTitle;
  final DateTime dueAt;
  final DateTime today;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onChooseDate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final days = List.generate(
      7,
      (index) => DateTime(today.year, today.month, today.day + index),
      growable: false,
    );

    return AppBottomSheetScaffold(
      backgroundColor: colors.surface,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.taskRescheduleTitle,
              style: AppTypography.sectionTitle.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              taskTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.surfaceRaised,
                shape: AppShapes.smoothRect(InboxPageTokens.groupRadius),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    for (var index = 0; index < days.length; index++) ...[
                      if (index > 0) const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: _QuickScheduleDateButton(
                          day: days[index],
                          localeTag: localeTag,
                          isDueDate: _sameDay(days[index], dueAt),
                          onPressed: onDateSelected,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Material(
              color: colors.surfaceRaised,
              shape: AppShapes.smoothRect(InboxPageTokens.groupRadius),
              clipBehavior: Clip.antiAlias,
              child: _TaskRescheduleOption(
                icon: AppIcons.calendar_month_outlined,
                title: l10n.taskRescheduleChooseDate,
                subtitle: l10n.taskRescheduleChooseDateHint,
                onPressed: onChooseDate,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.taskReschedulePreserveTime(
                DateFormat.Hm(localeTag).format(dueAt),
              ),
              style: AppTypography.caption.copyWith(
                color: colors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

class _QuickScheduleDateButton extends StatelessWidget {
  const _QuickScheduleDateButton({
    required this.day,
    required this.localeTag,
    required this.isDueDate,
    required this.onPressed,
  });

  final DateTime day;
  final String localeTag;
  final bool isDueDate;
  final ValueChanged<DateTime> onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final key = 'task-reschedule-date-${day.year}-${day.month}-${day.day}';

    return AppPressableSurface(
      key: ValueKey(key),
      onPressed: () => onPressed(day),
      semanticLabel: DateFormat.MMMEd(localeTag).format(day),
      selected: isDueDate,
      backgroundColor: isDueDate ? colors.primaryLight : Colors.transparent,
      borderRadius: AppShapes.smoothBorderRadius(AppRadius.dayCell),
      constraints: const BoxConstraints(minHeight: 64, minWidth: 36),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat.E(localeTag).format(day),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.micro.copyWith(
              color: isDueDate ? colors.primary : colors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            '${day.day}',
            style: AppTypography.bodyMedium.copyWith(
              color: isDueDate ? colors.primary : colors.textPrimary,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskRescheduleOption extends StatelessWidget {
  const _TaskRescheduleOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressableSurface(
      onPressed: onPressed,
      semanticLabel: '$title, $subtitle',
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md3,
      ),
      child: Row(
        children: [
          SettingsIconBadge(icon: icon, color: colors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            AppIcons.chevron_right,
            size: AppIconTokens.xs,
            color: colors.textTertiary,
          ),
        ],
      ),
    );
  }
}
