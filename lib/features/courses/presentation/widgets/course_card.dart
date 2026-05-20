import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/models/course.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';
import 'package:flutter/material.dart';

Color _colorFromHex(String hex) {
  final buffer = StringBuffer();
  if (hex.length == 6 || hex.length == 7) buffer.write('ff');
  buffer.write(hex.replaceFirst('#', ''));
  return Color(int.parse(buffer.toString(), radix: 16));
}

class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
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
          GestureDetector(
            onTap: onEdit,
            child: Icon(
              Icons.edit_outlined,
              color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: onDelete,
            child: Icon(
              Icons.delete_outline,
              color: isDark ? AppColors.darkError : AppColors.error,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
