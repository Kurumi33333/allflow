import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  bool _showCompleted = true;
  final Set<String> _completingIds = {};
  final Set<String> _exitingIds = {};
  final Set<String> _enteringIds = {};

  List<Task> get _tasks => ref.watch(todayTasksProvider).value ?? const [];

  List<Task> get _overdue => _tasks.where((t) {
        final today = _normalizeDate(DateTime.now());
        final dueDay = _normalizeDate(t.dueAt);
        return !t.isCompleted && dueDay.isBefore(today);
      }).toList();

  List<Task> get _upcoming => _tasks.where((t) {
        final today = _normalizeDate(DateTime.now());
        final dueDay = _normalizeDate(t.dueAt);
        return !t.isCompleted && !dueDay.isBefore(today);
      }).toList();

  List<Task> get _completed => _tasks.where((t) => t.isCompleted).toList();

  DateTime _normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  void _toggleComplete(Task task) {
    ref.read(taskActionsProvider.notifier).toggleComplete(task);
  }

  void _handleCompleteTap(Task task) {
    if (_completingIds.contains(task.id)) return;
    setState(() {
      _completingIds.add(task.id);
      _exitingIds.add(task.id);
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      _toggleComplete(task);
      if (mounted) {
        setState(() {
          _completingIds.remove(task.id);
          _exitingIds.remove(task.id);
          _enteringIds.add(task.id);
        });
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) {
            setState(() => _enteringIds.remove(task.id));
          }
        });
      }
    });
  }

  void _toggleImportant(Task task) {
    ref.read(taskActionsProvider.notifier).toggleImportant(task);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final dateStr = DateFormat('M月d日 EEEE', 'zh_CN').format(now);
    final pendingCount = _tasks.where((t) => !t.isCompleted).length;

    return AppPageScaffold(
      title: l10n.commonToday,
      floatingActionButton: _buildCaptureFab(context),
      children: [
        AppPageHeader(
          title: l10n.commonToday,
          subtitle: '$dateStr · ${l10n.todayPendingCount(pendingCount)}',
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        _buildPendingBanner(context),
        const SizedBox(height: AppSpacing.sectionGap),
        if (_overdue.isNotEmpty) ...[
          AppSectionHeader(
            title: l10n.todayOverdue,
            trailing: _buildCountBadge(context, _overdue.length),
          ),
          const SizedBox(height: AppSpacing.blockGap),
          ..._overdue.map(
            (task) => _buildTaskCard(context, task, isOverdue: true),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
        ],
        const SizedBox(height: AppSpacing.sectionGap),
        AppSectionHeader(
          title: l10n.todayUpcoming,
          trailing: _buildCountBadge(context, _upcoming.length),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        if (_upcoming.isEmpty)
          _buildUpcomingEmpty(context)
        else
          ..._upcoming.map(
            (task) => _buildTaskCard(context, task, isOverdue: false),
          ),
        const SizedBox(height: AppSpacing.sectionGap),
        _buildCompletedToggle(context),
        if (_showCompleted) ...[
          const SizedBox(height: AppSpacing.blockGap),
          if (_completed.isEmpty)
            AppEmptyState(
              icon: Icons.check_circle_outline,
              message: l10n.todayNoCompletedTasks,
              actionLabel: l10n.commonHide,
              onAction: () => setState(() => _showCompleted = false),
            )
          else
            ..._completed.map(
              (task) => _buildTaskCard(context, task, isOverdue: false),
            ),
        ],
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildCaptureFab(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CapturePage()),
      ),
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add, size: 20),
      label: Text(
        context.l10n.todayCapture,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      elevation: 4,
    );
  }

  Widget _buildCountBadge(BuildContext context, int count) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        '$count',
        style: AppTypography.captionBold.copyWith(
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildUpcomingEmpty(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Center(
        child: Text(
          '好好休息',
          style: AppTypography.bodyMedium.copyWith(
            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
          ),
        ),
      ),
    );
  }

  Widget _buildCheckbox(BuildContext context, Task task,
      {required bool isDark}) {
    final isCompleting = _completingIds.contains(task.id);
    final showFilled = task.isCompleted || isCompleting;
    final successColor = isDark ? AppColors.darkSuccess : AppColors.success;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    Widget checkbox = Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        border: Border.all(
          color: showFilled ? successColor : borderColor,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xs),
        color: showFilled ? successColor : null,
      ),
      child: showFilled
          ? CustomPaint(
              painter: _CheckmarkPainter(progress: 1.0),
            )
          : null,
    );

    if (isCompleting) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          final checkProgress = ((value - 0.2) / 0.8).clamp(0.0, 1.0);
          return Transform.scale(
            scale: value,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                border: Border.all(color: successColor, width: 2),
                borderRadius: BorderRadius.circular(AppRadius.xs),
                color: successColor,
              ),
              child: CustomPaint(
                painter: _CheckmarkPainter(progress: checkProgress),
              ),
            ),
          );
        },
      );
    }

    return checkbox;
  }

  Widget _buildTaskCard(BuildContext context, Task task,
      {required bool isOverdue}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitle = formatTaskSubtitle(task.dueAt);
    final deadlineColor = isOverdue
        ? (isDark ? AppColors.darkError : AppColors.error)
        : (isDark ? AppColors.darkPrimary : AppColors.primary);

    Widget card = AppCard(
      key: ValueKey(task.id),
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EditTaskPage(task: task)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _handleCompleteTap(task),
            child: _buildCheckbox(context, task, isDark: isDark),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: AppTypography.cardTitle.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      isOverdue
                          ? Icons.warning_amber_rounded
                          : Icons.schedule_outlined,
                      size: 13,
                      color: deadlineColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      subtitle,
                      style: AppTypography.meta.copyWith(
                        color: deadlineColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (task.courseName.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkPrimaryLight
                              : AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          task.courseName,
                          style: AppTypography.caption.copyWith(
                            color: isDark
                                ? AppColors.darkPrimary
                                : AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: () => _toggleImportant(task),
            child: Icon(
              task.isImportant ? Icons.star : Icons.star_border,
              color: task.isImportant
                  ? (isDark ? AppColors.darkWarning : AppColors.warning)
                  : (isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.textTertiary),
              size: 20,
            ),
          ),
        ],
      ),
    );

    if (_exitingIds.contains(task.id)) {
      card = TweenAnimationBuilder<double>(
        key: ValueKey('exit_${task.id}'),
        tween: Tween(begin: 1.0, end: 0.0),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          final clamped = value.clamp(0.0, 1.0);
          return Transform.scale(
            scale: value,
            child: Opacity(opacity: clamped, child: child),
          );
        },
        child: card,
      );
    }

    if (_enteringIds.contains(task.id)) {
      card = TweenAnimationBuilder<double>(
        key: ValueKey('enter_${task.id}'),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          final clamped = value.clamp(0.0, 1.0);
          return Transform.scale(
            scale: value,
            child: Opacity(opacity: clamped, child: child),
          );
        },
        child: card,
      );
    }

    return card;
  }

  Widget _buildPendingBanner(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final sharedTasks = ref.watch(sharedTasksProvider).value ?? [];
    final count = sharedTasks.length;
    return AppCard(
      backgroundColor:
          isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
      borderColor: isDark
          ? AppColors.darkPrimary.withValues(alpha: 0.3)
          : AppColors.primary.withValues(alpha: 0.15),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SpacesPage()),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: (isDark ? AppColors.darkPrimary : AppColors.primary)
                  .withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.groups_outlined,
                color:
                    isDark ? AppColors.darkPrimary : AppColors.primary,
                size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.todaySharedPending(count),
                  style: AppTypography.cardTitle.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                Text(
                  l10n.todaySharedPendingSubtitle,
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right,
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.textTertiary),
        ],
      ),
    );
  }

  Widget _buildCompletedToggle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return GestureDetector(
      onTap: () => setState(() => _showCompleted = !_showCompleted),
      child: Row(
        children: [
          Icon(
            _showCompleted
                ? Icons.keyboard_arrow_up
                : Icons.keyboard_arrow_down,
            color: isDark
                ? AppColors.darkTextTertiary
                : AppColors.textTertiary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            l10n.todayCompletedCount(_completed.length),
            style: AppTypography.meta.copyWith(
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.textTertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  final double progress;

  _CheckmarkPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.22, h * 0.52)
      ..lineTo(w * 0.42, h * 0.72)
      ..lineTo(w * 0.78, h * 0.28);

    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      paint,
    );
  }

  @override
  bool shouldRepaint(_CheckmarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
