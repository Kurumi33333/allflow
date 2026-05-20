import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';

class EditTaskContent extends StatelessWidget {
  const EditTaskContent({
    super.key,
    required this.task,
    required this.isDark,
    required this.titleController,
    required this.courseController,
    required this.dueAt,
    required this.onSave,
    required this.onToggleImportant,
    required this.onToggleCompleted,
    required this.onPickDeadline,
    required this.onPickCourse,
    required this.onShowInfo,
  });

  final Task task;
  final bool isDark;
  final TextEditingController titleController;
  final TextEditingController courseController;
  final DateTime dueAt;
  final VoidCallback onSave;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;
  final VoidCallback onPickDeadline;
  final VoidCallback onPickCourse;
  final void Function(String message) onShowInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        _TopBar(
          isDark: isDark,
          title: l10n.editTaskTitle,
          onSave: onSave,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
            children: [
              _TitleCard(
                isDark: isDark,
                task: task,
                titleController: titleController,
                courseController: courseController,
                onToggleImportant: onToggleImportant,
                onToggleCompleted: onToggleCompleted,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              _ScheduleSection(
                isDark: isDark,
                task: task,
                dueAt: dueAt,
                onPickDeadline: onPickDeadline,
                onPickCourse: onPickCourse,
                onShowInfo: onShowInfo,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              _NotesSection(isDark: isDark, note: task.note, noNotesText: l10n.editTaskNoNotes),
              const SizedBox(height: AppSpacing.sectionGap),
              _SourceSection(
                isDark: isDark,
                sourceText: task.sourceText,
                noSourceText: l10n.editTaskNoSourceText,
              ),
              const SizedBox(height: AppSpacing.xl),
              _SaveButton(isDark: isDark, label: l10n.commonSave, onPressed: onSave),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.isDark,
    required this.title,
    required this.onSave,
  });

  final bool isDark;
  final String title;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title,
              style: AppTypography.navTitle.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: onSave,
            child: Text(
              context.l10n.commonSave,
              style: TextStyle(
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleCard extends StatelessWidget {
  const _TitleCard({
    required this.isDark,
    required this.task,
    required this.titleController,
    required this.courseController,
    required this.onToggleImportant,
    required this.onToggleCompleted,
  });

  final bool isDark;
  final Task task;
  final TextEditingController titleController;
  final TextEditingController courseController;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SectionCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _LeadingIcon(
                isDark: isDark,
                icon: Icons.edit_outlined,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextField(
                  controller: titleController,
                  style: AppTypography.titleLarge.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: '输入任务标题',
                    hintStyle: AppTypography.titleLarge.copyWith(
                      color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                    ),
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _LeadingIcon(isDark: isDark, icon: Icons.school_outlined),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextField(
                  controller: courseController,
                  style: AppTypography.bodyLarge.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: l10n.editTaskCourse,
                    hintStyle: AppTypography.bodyLarge.copyWith(
                      color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                    ),
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            children: [
              _TagChip(
                isDark: isDark,
                icon: Icons.star_outline,
                label: l10n.editTaskImportant,
                selected: task.isImportant,
                onTap: onToggleImportant,
              ),
              _TagChip(
                isDark: isDark,
                icon: null,
                label: task.isCompleted ? l10n.editTaskCompleted : l10n.editTaskPending,
                selected: task.isCompleted,
                onTap: onToggleCompleted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScheduleSection extends StatelessWidget {
  const _ScheduleSection({
    required this.isDark,
    required this.task,
    required this.dueAt,
    required this.onPickDeadline,
    required this.onPickCourse,
    required this.onShowInfo,
  });

  final bool isDark;
  final Task task;
  final DateTime dueAt;
  final VoidCallback onPickDeadline;
  final VoidCallback onPickCourse;
  final void Function(String message) onShowInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SectionCard(
      isDark: isDark,
      child: Column(
        children: [
          _EditRow(
            isDark: isDark,
            icon: Icons.calendar_today_outlined,
            label: l10n.editTaskDeadline,
            value: formatTaskSubtitle(dueAt),
            onTap: onPickDeadline,
          ),
          _Divider(isDark: isDark),
          _EditRow(
            isDark: isDark,
            icon: Icons.school_outlined,
            label: l10n.editTaskCourse,
            value: task.courseName.isEmpty ? '未设置' : task.courseName,
            onTap: onPickCourse,
          ),
          _Divider(isDark: isDark),
          _EditRow(
            isDark: isDark,
            icon: Icons.notifications_outlined,
            label: l10n.editTaskReminders,
            value: l10n.editTaskReminderValue,
            onTap: () => onShowInfo(l10n.editTaskReminders),
          ),
        ],
      ),
    );
  }
}

class _NotesSection extends StatelessWidget {
  const _NotesSection({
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
    return _SectionCard(
      isDark: isDark,
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.notes_outlined,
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

class _SourceSection extends StatelessWidget {
  const _SourceSection({
    required this.isDark,
    required this.sourceText,
    required this.noSourceText,
  });

  final bool isDark;
  final String? sourceText;
  final String noSourceText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SectionCard(
      isDark: isDark,
      backgroundColor: isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
      borderColor: isDark
          ? AppColors.darkPrimary.withValues(alpha: 0.2)
          : AppColors.primary.withValues(alpha: 0.12),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.source_outlined,
                size: 18,
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.editTaskSourceContext,
                style: AppTypography.captionBold.copyWith(
                  color: isDark ? AppColors.darkPrimary : AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            sourceText ?? noSourceText,
            textAlign: TextAlign.center,
            style: AppTypography.bodyLarge.copyWith(
              height: 1.6,
              fontStyle: FontStyle.italic,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    required this.isDark,
    required this.label,
    required this.onPressed,
  });

  final bool isDark;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? AppColors.darkPrimary : AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          elevation: 0,
        ),
        child: Text(
          label,
          style: AppTypography.button.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.isDark,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.cardPaddingLarge),
    this.backgroundColor,
    this.borderColor,
  });

  final bool isDark;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? (isDark ? AppColors.darkSurfaceRaised : Colors.white),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: borderColor ??
              (isDark ? AppColors.darkBorder : AppColors.border.withValues(alpha: 0.7)),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF1F1F26).withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: child,
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  const _LeadingIcon({required this.isDark, required this.icon});

  final bool isDark;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(
        icon,
        size: 20,
        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.isDark,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final bool isDark;
  final IconData? icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight)
              : (isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary),
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected
                    ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                    : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTypography.chipText.copyWith(
                color: selected
                    ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                    : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditRow extends StatelessWidget {
  const _EditRow({
    required this.isDark,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final bool isDark;
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardPadding,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            _LeadingIcon(isDark: isDark, icon: icon),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTypography.captionBold.copyWith(
                      color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: AppTypography.bodyMedium.copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 56,
      color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
    );
  }
}
