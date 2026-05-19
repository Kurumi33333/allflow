import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/features/courses/presentation/providers/courses_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditTaskPage extends ConsumerStatefulWidget {
  const EditTaskPage({super.key, this.task});

  final Task? task;

  @override
  ConsumerState<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends ConsumerState<EditTaskPage> {
  late final Task _task;
  late final TextEditingController _titleController;
  late final TextEditingController _courseController;
  DateTime _dueAt = DateTime.now().add(const Duration(days: 1));

  @override
  void initState() {
    super.initState();
    _task = widget.task ??
        Task(
          id: 'new_${DateTime.now().millisecondsSinceEpoch}',
          userId: 'local_user',
          title: '',
          dueAt: _dueAt,
        );
    _dueAt = _task.dueAt;
    _titleController = TextEditingController(text: _task.title);
    _courseController = TextEditingController(text: _task.courseName);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _courseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, isDark, l10n),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal),
                children: [
                  _buildTitleCard(isDark, l10n),
                  const SizedBox(height: AppSpacing.sectionGap),
                  _buildScheduleSection(isDark, l10n),
                  const SizedBox(height: AppSpacing.sectionGap),
                  _buildNotesSection(isDark, l10n),
                  const SizedBox(height: AppSpacing.sectionGap),
                  _buildSourceContextSection(isDark, l10n),
                  const SizedBox(height: AppSpacing.xl),
                  _buildSaveButton(isDark, l10n),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(
      BuildContext context, bool isDark, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new,
                size: 20,
                color:
                    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.editTaskTitle,
              style: AppTypography.navTitle.copyWith(
                color:
                    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: _saveTask,
            child: Text(
              l10n.commonSave,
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

  Widget _buildTitleCard(bool isDark, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceRaised : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder
              : AppColors.border.withValues(alpha: 0.7),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceSecondary
                      : AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(Icons.edit_outlined,
                    size: 20,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextField(
                  controller: _titleController,
                  style: AppTypography.titleLarge.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: '输入任务标题',
                    hintStyle: AppTypography.titleLarge.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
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
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceSecondary
                      : AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(Icons.school_outlined,
                    size: 20,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextField(
                  controller: _courseController,
                  style: AppTypography.bodyLarge.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: l10n.editTaskCourse,
                    hintStyle: AppTypography.bodyLarge.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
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
              _buildTag(isDark, Icons.star_outline, l10n.editTaskImportant,
                  _task.isImportant, () {
                setState(() => _task.isImportant = !_task.isImportant);
              }),
              _buildTag(
                  isDark,
                  null,
                  _task.isCompleted
                      ? l10n.editTaskCompleted
                      : l10n.editTaskPending,
                  _task.isCompleted, () {
                setState(() => _task.isCompleted = !_task.isCompleted);
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(bool isDark, IconData? icon, String label, bool isSelected,
      VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight)
              : (isDark
                  ? AppColors.darkSurfaceSecondary
                  : AppColors.surfaceSecondary),
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 14,
                  color: isSelected
                      ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary)),
              const SizedBox(width: 4),
            ],
            Text(label,
                style: AppTypography.chipText.copyWith(
                  color: isSelected
                      ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleSection(bool isDark, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceRaised : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder
              : AppColors.border.withValues(alpha: 0.7),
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
      child: Column(
        children: [
          _buildEditRow(isDark,
              icon: Icons.calendar_today_outlined,
              label: l10n.editTaskDeadline,
              value: formatTaskSubtitle(_dueAt),
              onTap: _pickDeadline),
          Divider(
            height: 1,
            indent: 56,
            color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
          ),
          _buildEditRow(isDark,
              icon: Icons.school_outlined,
              label: l10n.editTaskCourse,
              value: _task.courseName.isEmpty ? '未设置' : _task.courseName,
              onTap: _pickCourse),
          Divider(
            height: 1,
            indent: 56,
            color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
          ),
          _buildEditRow(isDark,
              icon: Icons.notifications_outlined,
              label: l10n.editTaskReminders,
              value: l10n.editTaskReminderValue,
              onTap: () => _showInfo(context, l10n.editTaskReminders)),
        ],
      ),
    );
  }

  Widget _buildNotesSection(bool isDark, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceRaised : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder
              : AppColors.border.withValues(alpha: 0.7),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notes_outlined,
                  size: 20,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.editTaskNotes,
                  style: AppTypography.cardTitle.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  )),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _task.note ?? l10n.editTaskNoNotes,
            style: AppTypography.bodyLarge.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSourceContextSection(bool isDark, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: isDark
              ? AppColors.darkPrimary.withValues(alpha: 0.2)
              : AppColors.primary.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.source_outlined,
                  size: 18,
                  color: isDark ? AppColors.darkPrimary : AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.editTaskSourceContext,
                  style: AppTypography.captionBold.copyWith(
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
                  )),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            _task.sourceText ?? l10n.editTaskNoSourceText,
            textAlign: TextAlign.center,
            style: AppTypography.bodyLarge.copyWith(
              height: 1.6,
              fontStyle: FontStyle.italic,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(bool isDark, AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _saveTask,
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? AppColors.darkPrimary : AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          elevation: 0,
        ),
        child: Text(
          '保存任务',
          style: AppTypography.button.copyWith(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildEditRow(
    bool isDark, {
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardPadding,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkPrimaryLight
                    : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon,
                  color: isDark ? AppColors.darkPrimary : AppColors.primary,
                  size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: AppTypography.captionBold.copyWith(
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.textTertiary,
                      )),
                  const SizedBox(height: 2),
                  Text(value,
                      style: AppTypography.bodyMedium.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      )),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
                size: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _saveTask() async {
    final updated = Task(
      id: _task.id,
      userId: _task.userId,
      title: _titleController.text.trim(),
      dueAt: _dueAt,
      courseId: _task.courseId,
      courseName: _courseController.text.trim(),
      isImportant: _task.isImportant,
      isCompleted: _task.isCompleted,
      status: _task.status,
      completedAt: _task.completedAt,
      note: _task.note,
      sourceId: _task.sourceId,
      sourceText: _task.sourceText,
      createdAt: _task.createdAt,
      updatedAt: DateTime.now(),
    );
    final actions = ref.read(taskActionsProvider.notifier);
    if (widget.task == null) {
      await actions.createTask(updated);
    } else {
      await actions.updateTask(updated);
    }
    if (mounted) {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueAt,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueAt),
    );
    if (time == null) return;
    setState(() => _dueAt =
        DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _pickCourse() async {
    final courses = ref.read(coursesProvider).value ?? const [];
    if (courses.isEmpty) {
      _showInfo(context, '暂无可选课程');
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (sheetContext) {
        final isSheetDark =
            Theme.of(sheetContext).brightness == Brightness.dark;
        final l10n = sheetContext.l10n;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: AppSpacing.md),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isSheetDark ? AppColors.darkBorder : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal),
                child: Text(
                  l10n.editTaskCourse,
                  style: AppTypography.sectionTitle.copyWith(
                    color: isSheetDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ...courses.map(
                (course) => InkWell(
                  onTap: () => Navigator.of(sheetContext).pop(course.name),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSheetDark
                                ? AppColors.darkPrimaryLight
                                : AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Icon(Icons.school_outlined,
                              size: 18,
                              color: isSheetDark
                                  ? AppColors.darkPrimary
                                  : AppColors.primary),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            course.name,
                            style: AppTypography.bodyMedium.copyWith(
                              color: isSheetDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right,
                            size: 20,
                            color: isSheetDark
                                ? AppColors.darkTextTertiary
                                : AppColors.textTertiary),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        );
      },
    );
    if (picked != null) {
      setState(() => _courseController.text = picked);
    }
  }

  void _showInfo(BuildContext context, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('OK')),
        ],
      ),
    );
  }
}
