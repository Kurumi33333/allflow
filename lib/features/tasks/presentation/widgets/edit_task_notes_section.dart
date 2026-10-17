import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class EditTaskNotesSection extends StatelessWidget {
  const EditTaskNotesSection({
    super.key,
    required this.isDark,
    required this.note,
    required this.noNotesText,
    required this.onShowSourceText,
    required this.onShowAiRawResponse,
    required this.showSourceTextAction,
    required this.showAiRawAction,
  });

  final bool isDark;
  final String? note;
  final String noNotesText;
  final VoidCallback onShowSourceText;
  final VoidCallback onShowAiRawResponse;
  final bool showSourceTextAction;
  final bool showAiRawAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasAction = showSourceTextAction || showAiRawAction;
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPadding,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsIconBadge(
                icon: AppIcons.notes_outlined,
                color: SettingsIconBadge.gray,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.editTaskNotes,
                      style: AppTypography.cardTitle
                          .copyWith(color: colors.textPrimary),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      note ?? noNotesText,
                      style: AppTypography.bodyMedium
                          .copyWith(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (hasAction) ...[
          if (showSourceTextAction) ...[
            EditTaskDivider(isDark: isDark),
            EditTaskRow(
              isDark: isDark,
              icon: AppIcons.description_outlined,
              iconColor: SettingsIconBadge.indigo,
              label: '查看原文',
              value: '',
              onTap: onShowSourceText,
            ),
          ],
          if (showAiRawAction) ...[
            EditTaskDivider(isDark: isDark),
            EditTaskRow(
              isDark: isDark,
              icon: AppIcons.bug_report_outlined,
              iconColor: SettingsIconBadge.teal,
              label: '查看识别结果',
              value: '',
              onTap: onShowAiRawResponse,
            ),
          ],
        ],
      ],
    );
  }
}
