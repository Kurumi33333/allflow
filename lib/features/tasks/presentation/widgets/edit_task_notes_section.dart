import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class EditTaskNotesSection extends StatelessWidget {
  const EditTaskNotesSection({
    super.key,
    required this.isDark,
    required this.note,
    required this.noNotesText,
  });

  final bool isDark;
  final String? note;
  final String noNotesText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EditTaskSectionCard(
      isDark: isDark,
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.notes_outlined,
                size: 20,
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.editTaskNotes,
                style: AppTypography.cardTitle.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            note ?? noNotesText,
            style: AppTypography.bodyLarge.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

