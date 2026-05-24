import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/courses/presentation/providers/courses_provider.dart';
import 'package:allflow/models/course.dart';
import 'package:allflow/shared/widgets/app_primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CourseEditorSheet extends ConsumerStatefulWidget {
  const CourseEditorSheet({
    super.key,
    required this.isDark,
    required this.course,
  });

  final bool isDark;
  final Course? course;

  @override
  ConsumerState<CourseEditorSheet> createState() => _CourseEditorSheetState();
}

class _CourseEditorSheetState extends ConsumerState<CourseEditorSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.course?.name ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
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
              color: widget.isDark ? AppColors.darkBorder : AppColors.border,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            widget.course == null ? l10n.coursesAddNew : l10n.coursesEdit,
            style: AppTypography.pageTitle.copyWith(
              color: widget.isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.coursesNameLabel,
            style: AppTypography.cardTitle.copyWith(
              color: widget.isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _controller,
            style: TextStyle(
              color: widget.isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: l10n.coursesNameHint,
              hintStyle: AppTypography.bodyMedium.copyWith(
                color: widget.isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            label: widget.course == null ? l10n.coursesCreate : l10n.coursesSaveChanges,
            onPressed: () async {
              final name = _controller.text.trim();
              final notifier = ref.read(coursesProvider.notifier);
              if (widget.course == null) {
                await notifier.addCourse(
                  Course(
                    id: '',
                    userId: Supabase.instance.client.auth.currentUser?.id ?? 'local_user',
                    name: name,
                    colorHex: '#007AFF',
                    activeTaskCount: 0,
                  ),
                );
              } else {
                await notifier.updateCourse(
                  Course(
                    id: widget.course!.id,
                    userId: widget.course!.userId,
                    name: name,
                    colorHex: widget.course!.colorHex,
                    activeTaskCount: widget.course!.activeTaskCount,
                  ),
                );
              }
              if (!context.mounted) return;
              Navigator.of(context).maybePop();
            },
          ),
        ],
      ),
    );
  }
}
