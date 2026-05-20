import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/courses/presentation/providers/courses_provider.dart';
import 'package:allflow/features/courses/presentation/widgets/course_card.dart';
import 'package:allflow/features/courses/presentation/widgets/course_editor_sheet.dart';
import 'package:allflow/features/courses/presentation/widgets/courses_intro_card.dart';
import 'package:allflow/models/course.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_primary_button.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CoursesPage extends ConsumerStatefulWidget {
  const CoursesPage({super.key});

  @override
  ConsumerState<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends ConsumerState<CoursesPage> {
  List<Course> get _courses => ref.watch(coursesProvider).value ?? const [];

  void _openCourseSheet(BuildContext context, {Course? course}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurfaceRaised : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (_) => CourseEditorSheet(isDark: isDark, course: course),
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
              await ref.read(coursesProvider.notifier).removeCourse(course.id);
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
                  icon: Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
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
        CoursesIntroCard(
          isDark: isDark,
          message: l10n.coursesIntro,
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
            (course) => CourseCard(
              course: course,
              isDark: isDark,
              onEdit: () => _openCourseSheet(context, course: course),
              onDelete: () => _confirmDelete(context, course),
            ),
          ),
      ],
    );
  }
}
