import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/courses/presentation/providers/courses_provider.dart';
import 'package:allflow/models/course.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_primary_button.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Color _colorFromHex(String hex) {
  final buffer = StringBuffer();
  if (hex.length == 6 || hex.length == 7) buffer.write('ff');
  buffer.write(hex.replaceFirst('#', ''));
  return Color(int.parse(buffer.toString(), radix: 16));
}

class CoursesPage extends ConsumerStatefulWidget {
  const CoursesPage({super.key});

  @override
  ConsumerState<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends ConsumerState<CoursesPage> {
  List<Course> get _courses =>
      ref.watch(coursesProvider).value ?? const [];

  void _openCourseSheet(BuildContext context, {Course? course}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final controller =
        TextEditingController(text: course?.name ?? '');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          isDark ? AppColors.darkSurfaceRaised : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (sheetContext) {
        final bottomInset =
            MediaQuery.viewInsetsOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            bottomInset + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                course == null
                    ? l10n.coursesAddNew
                    : l10n.coursesEdit,
                style: AppTypography.pageTitle.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.coursesNameLabel,
                style: AppTypography.cardTitle.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: controller,
                style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: l10n.coursesNameHint,
                  hintStyle: AppTypography.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: course == null
                    ? l10n.coursesCreate
                    : l10n.coursesSaveChanges,
                onPressed: () async {
                  final name = controller.text.trim();
                  if (course == null) {
                    await ref
                        .read(coursesProvider.notifier)
                        .addCourse(
                          Course(
                            id: '',
                            userId: Supabase
                                    .instance
                                    .client
                                    .auth
                                    .currentUser
                                    ?.id ??
                                'local_user',
                            name: name,
                            colorHex: '#007AFF',
                            activeTaskCount: 0,
                          ),
                        );
                  } else {
                   await ref
                        .read(coursesProvider.notifier)
                        .updateCourse(
                          Course(
                            id: course.id,
                            userId: course.userId,
                            name: name,
                            colorHex: course.colorHex,
                            activeTaskCount:
                                course.activeTaskCount,
                          ),
                        );
                  }
                  if (!sheetContext.mounted) return;
                  Navigator.of(sheetContext).maybePop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, Course course) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(l10n.coursesDeleteTitle),
        content: Text(l10n.coursesDeleteConfirm(course.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).maybePop(),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () async {
              await ref
                  .read(coursesProvider.notifier)
                  .removeCourse(course.id);
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).maybePop();
            },
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return AppPageScaffold(
      title: l10n.coursesTitle,
      children: [
        AppPageHeader(
          leading: Navigator.of(context).canPop()
              ? IconButton(
                  icon: Icon(Icons.arrow_back_ios_new,
                      size: 20,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary),
                  onPressed: () => Navigator.of(context).maybePop(),
                )
              : null,
          title: l10n.coursesTitle,
          trailing: AppPrimaryButton(
            label: l10n.coursesAddNew,
            expand: false,
            onPressed: () => _openCourseSheet(context),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        AppCard(
          backgroundColor:
              isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
          borderColor: isDark
              ? AppColors.darkPrimary.withValues(alpha: 0.2)
              : AppColors.primary.withValues(alpha: 0.12),
          showShadow: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline,
                  color: isDark
                      ? AppColors.darkPrimary
                      : AppColors.primary,
                  size: 20),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  l10n.coursesIntro,
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        AppSectionHeader(title: l10n.coursesYourCourses),
        const SizedBox(height: AppSpacing.blockGap),
        if (_courses.isEmpty)
          AppEmptyState(
            icon: Icons.school_outlined,
            message: l10n.coursesEmpty,
            actionLabel: l10n.coursesCreateCategory,
            onAction: () => _openCourseSheet(context),
          )
        else
          ..._courses.map(
            (course) => _CourseCard(
              course: course,
              isDark: isDark,
              onEdit: () =>
                  _openCourseSheet(context, course: course),
              onDelete: () => _confirmDelete(context, course),
            ),
          ),
      ],
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.course,
    required this.isDark,
    required this.onEdit,
    required this.onDelete,
  });

  final Course course;
  final bool isDark;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AppTaskCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      title: course.name,
      subtitle: context.l10n
          .coursesActiveTasks(course.activeTaskCount),
      leading: Container(
        width: 8,
        height: 36,
        decoration: BoxDecoration(
          color: _colorFromHex(course.colorHex),
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onEdit,
            child: Icon(
              Icons.edit_outlined,
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.textTertiary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: onDelete,
            child: Icon(
              Icons.delete_outline,
              color:
                  isDark ? AppColors.darkError : AppColors.error,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
