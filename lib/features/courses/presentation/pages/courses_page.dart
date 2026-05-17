import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/courses/presentation/providers/courses_provider.dart';
import 'package:allflow/models/course.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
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
  List<Course> get _courses => ref.watch(coursesProvider).value ?? const [];

  void _openCourseSheet(BuildContext context, {Course? course}) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final controller = TextEditingController(text: course?.name ?? '');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (context) {
        final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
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
              Text(
                course == null ? l10n.coursesAddNew : l10n.coursesEdit,
                style: AppTypography.pageTitle.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.coursesNameLabel,
                style: AppTypography.cardTitle.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: controller,
                style: TextStyle(color: theme.colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: l10n.coursesNameHint,
                  hintStyle: AppTypography.bodyMedium.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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
                    await ref.read(coursesProvider.notifier).addCourse(
                          Course(
                            id: '',
                            userId:
                                Supabase.instance.client.auth.currentUser?.id ??
                                    'local_user',
                            name: name,
                            colorHex: '#5B5BD6',
                            activeTaskCount: 0,
                          ),
                        );
                  } else {
                    await ref.read(coursesProvider.notifier).updateCourse(
                          Course(
                            id: course.id,
                            userId: course.userId,
                            name: name,
                            colorHex: course.colorHex,
                            activeTaskCount: course.activeTaskCount,
                          ),
                        );
                  }
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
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
      builder: (context) => AlertDialog(
        title: Text(l10n.coursesDeleteTitle),
        content: Text(l10n.coursesDeleteConfirm(course.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(coursesProvider.notifier).removeCourse(course.id);
              if (!context.mounted) return;
              Navigator.of(context).pop();
            },
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AppPageScaffold(
      title: l10n.coursesTitle,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: Center(
            child: AppPrimaryButton(
              label: l10n.coursesAddNew,
              expand: false,
              onPressed: () => _openCourseSheet(context),
            ),
          ),
        ),
      ],
      children: [
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          backgroundColor: theme.colorScheme.primary,
          borderColor: theme.colorScheme.primary,
          padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onPrimary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.info_outline,
                  color: theme.colorScheme.primary,
                  size: 16,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  l10n.coursesIntro,
                  style: AppTypography.meta.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.w500,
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
              onEdit: () => _openCourseSheet(context, course: course),
              onDelete: () => _confirmDelete(context, course),
            ),
          ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.course,
    required this.onEdit,
    required this.onDelete,
  });

  final Course course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppTaskCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      title: course.name,
      subtitle: context.l10n.coursesActiveTasks(course.activeTaskCount),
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
          IconButton(
            icon: Icon(
              Icons.edit_outlined,
              color: theme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
            onPressed: onEdit,
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outline,
              color: theme.colorScheme.error,
              size: 20,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
