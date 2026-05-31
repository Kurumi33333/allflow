import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';

Future<void> showInboxSearchDialog({
  required BuildContext context,
  required List<Task> tasks,
  required ValueChanged<Task> onTaskSelected,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final l10n = ctx.l10n;
      String query = '';
      return StatefulBuilder(
        builder: (ctx, setDialogState) {
          final results = _searchTasks(tasks, query);
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            title: Text(l10n.commonSearch),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: l10n.commonSearch,
                      prefixIcon: Icon(
                        AppIcons.search_outlined,
                        size: AppIconTokens.iconSizeSm,
                      ),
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
                        itemBuilder: (_, index) {
                          final task = results[index];
                          return AppPressMotion(
                            enabled: true,
                            child: InkWell(
                              onTap: () {
                                Navigator.of(ctx).maybePop();
                                onTaskSelected(task);
                              },
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs2,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      AppIcons.search_outlined,
                                      size: AppIconTokens.iconSizeSm,
                                      color: AppColors.textTertiary,
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            task.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.cardTitle,
                                          ),
                                          const SizedBox(
                                            height: AppSpacing.micro,
                                          ),
                                          Text(
                                            formatTaskSubtitle(task.dueAt),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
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

List<Task> _searchTasks(List<Task> tasks, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return const [];
  return tasks
      .where(
        (task) => [
          task.title,
          task.courseName,
          task.note ?? '',
          task.sourceText ?? '',
        ].any((field) => field.toLowerCase().contains(normalized)),
      )
      .toList();
}
