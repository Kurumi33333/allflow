import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/courses/presentation/providers/courses_provider.dart';
import 'package:allflow/models/course.dart';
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
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(course == null ? l10n.coursesAddNew : l10n.coursesEdit,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface)),
              const SizedBox(height: 20),
              Text(l10n.coursesNameLabel,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: theme.colorScheme.onSurface)),
              const SizedBox(height: 10),
              TextField(
                controller: controller,
                style: TextStyle(color: theme.colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: l10n.coursesNameHint,
                  hintStyle: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant, fontSize: 14),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                          color: theme.colorScheme.outlineVariant
                              .withValues(alpha: 0.6))),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: theme.colorScheme.primary)),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.35),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    final name = controller.text.trim();
                    if (course == null) {
                      await ref.read(coursesProvider.notifier).addCourse(Course(
                        id: 'c${DateTime.now().millisecondsSinceEpoch}',
                        userId: Supabase.instance.client.auth.currentUser?.id ?? 'local_user',
                        name: name,
                        colorHex: '#5D5FEF',
                        activeTaskCount: 0,
                      ));
                    } else {
                      await ref.read(coursesProvider.notifier).updateCourse(Course(
                        id: course.id,
                        userId: course.userId,
                        name: name,
                        colorHex: course.colorHex,
                        activeTaskCount: course.activeTaskCount,
                      ));
                    }
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0),
                  child: Text(
                      course == null
                          ? l10n.coursesCreate
                          : l10n.coursesSaveChanges,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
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
              child: Text(l10n.commonCancel)),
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
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
            icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
            onPressed: () => Navigator.of(context).pop()),
        title: Text(l10n.coursesTitle,
            style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold)),
        centerTitle: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: ElevatedButton(
              onPressed: () => _openCourseSheet(context),
              style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  elevation: 0),
              child: Text(l10n.coursesAddNew,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(16)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                      color: theme.colorScheme.onPrimary,
                      shape: BoxShape.circle),
                  child: Icon(Icons.info_outline,
                      color: theme.colorScheme.primary, size: 16),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    l10n.coursesIntro,
                    style: TextStyle(
                        color: theme.colorScheme.onPrimary,
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text(l10n.coursesYourCourses,
              style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
          const SizedBox(height: 16),
          if (_courses.isEmpty)
            Center(
                child: Text(l10n.coursesEmpty,
                    style:
                        TextStyle(color: theme.colorScheme.onSurfaceVariant)))
          else
            ..._courses.map((course) => _CourseCard(
                course: course,
                onEdit: () => _openCourseSheet(context, course: course),
                onDelete: () => _confirmDelete(context, course))),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => _openCourseSheet(context),
              style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0),
              child: Text(l10n.coursesCreateCategory,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard(
      {required this.course, required this.onEdit, required this.onDelete});
  final Course course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6))),
      child: Row(
        children: [
          Container(
              width: 8,
              height: 36,
              decoration: BoxDecoration(
                  color: _colorFromHex(course.colorHex), borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(course.name,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: theme.colorScheme.onSurface)),
                const SizedBox(height: 4),
                Text(context.l10n.coursesActiveTasks(course.activeTaskCount),
                    style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12)),
              ],
            ),
          ),
          IconButton(
              icon: Icon(Icons.edit_outlined,
                  color: theme.colorScheme.onSurfaceVariant, size: 20),
              onPressed: onEdit),
          IconButton(
              icon: Icon(Icons.delete_outline,
                  color: theme.colorScheme.error, size: 20),
              onPressed: onDelete),
        ],
      ),
    );
  }
}
