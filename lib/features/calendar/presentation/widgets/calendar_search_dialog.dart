import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';

Future<void> showCalendarSearchDialog({
  required BuildContext context,
  required String title,
  required List<Task> tasks,
  required ValueChanged<DateTime> onSelectTaskDate,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final l10n = ctx.l10n;
      String query = '';
      return StatefulBuilder(
        builder: (ctx, setDialogState) {
          final results = query.isEmpty
              ? const <Task>[]
              : tasks
                  .where(
                    (task) =>
                        task.title.toLowerCase().contains(query.toLowerCase()),
                  )
                  .toList();
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            title: Text(title),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: l10n.calendarNoTasks,
                      prefixIcon: Icon(AppIcons.search_outlined,
                          size: AppIconTokens.iconSizeSm),
                    ),
                    onChanged: (value) => setDialogState(() => query = value),
                  ),
                  if (results.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: results.length,
                        itemBuilder: (_, i) {
                          final task = results[i];
                          return AppPressMotion(
                            enabled: true,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.of(ctx).maybePop();
                                onSelectTaskDate(task.dueAt);
                              },
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs2,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: AppIconTokens.iconSizeSm,
                                      height: AppIconTokens.iconSizeSm,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.border,
                                          width: AppSpacing.micro,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            task.title,
                                            style: AppTypography.cardTitle,
                                          ),
                                          const SizedBox(
                                              height: AppSpacing.micro),
                                          Text(
                                            task.courseName.isEmpty
                                                ? formatTimeOnly(task.dueAt)
                                                : '${task.courseName} · ${formatTimeOnly(task.dueAt)}',
                                            style: AppTypography.meta,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              AppButton(
                onPressed: () => Navigator.of(ctx).maybePop(),
                label: l10n.commonClose,
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
                expand: false,
              ),
            ],
          );
        },
      );
    },
  );
}
