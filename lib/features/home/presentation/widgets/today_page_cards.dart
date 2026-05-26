import 'dart:math' as math;
import 'dart:ui';

import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:motor/motor.dart';

class TodayTopHeroHeader extends StatelessWidget {
  const TodayTopHeroHeader({super.key, required this.displayName});

  final String displayName;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final safeName = displayName.trim().isEmpty ? '用户' : displayName.trim();
    final initial = safeName.substring(0, 1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '今日概览',
                style: textTheme.bodyMedium,
              ),
              const Gap(AppSpacing.md3),
              Text(
                'Hi,  $safeName',
                style: AppTypography.headlineMedium.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Gap(AppSpacing.sm + 2),
              Text(
                '专注当下，高效完成每一件事',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const Gap(AppSpacing.md - 2),
        Container(
          width: 74,
          height: 74,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colorScheme.primaryContainer, colorScheme.primary],
            ),
            border: Border.all(color: AppColors.surfaceOverlay.withValues(alpha: 0.88), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.22),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: AppTypography.titleLarge.copyWith(
              color: colorScheme.onPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class TodayTwoSegmentSwitch extends StatelessWidget {
  const TodayTwoSegmentSwitch({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tabs = ['今日任务', '共享任务'];
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.button),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: 76,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.surfaceOverlay.withValues(alpha: 0.32),
            borderRadius: BorderRadius.circular(AppRadius.button),
            border: Border.all(color: AppColors.surfaceOverlay.withValues(alpha: 0.72), width: 1.1),
          ),
          child: Row(
            children: List.generate(2, (index) {
              final active = selectedIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(index),
                  child: SingleMotionBuilder(
                    value: active ? 1.0 : 0.0,
                    from: active ? 0.0 : null,
                    motion: const MaterialSpringMotion.standardEffectsDefault(),
                    builder: (context, value, child) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOverlay.withValues(alpha: 0.44 * value),
                          borderRadius: BorderRadius.circular(AppRadius.button),
                          border: Border.all(
                            color: AppColors.surfaceOverlay.withValues(alpha: 0.58 * value),
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: child,
                      );
                    },
                    child: Text(
                      tabs[index],
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: active ? colorScheme.primary : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class TodaySectionHead extends StatelessWidget {
  const TodaySectionHead({
    super.key,
    required this.title,
    required this.trailing,
    this.trailingIcon = Icons.chevron_right_rounded,
  });

  final String title;
  final String trailing;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: textTheme.titleLarge,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              trailing,
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
            ),
            Icon(
              trailingIcon,
              size: 23,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ],
    );
  }
}

class TodayUpcomingCard extends StatelessWidget {
  const TodayUpcomingCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onCompleteTap,
    required this.isTransitioningOut,
  });

  final Task task;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;
  final bool isTransitioningOut;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isMath = task.courseName.contains('数学');
    final icon = isMath ? Icons.functions_rounded : Icons.science_outlined;
    final iconBg = isMath ? colorScheme.secondaryContainer : colorScheme.tertiaryContainer;
    final iconFg = isMath ? colorScheme.onSecondaryContainer : colorScheme.onTertiaryContainer;
    final dueLabel = formatTaskSubtitle(task.dueAt);

    return SingleMotionBuilder(
      value: isTransitioningOut ? 0.0 : 1.0,
      from: 0.0,
      motion: const MaterialSpringMotion.expressiveSpatialDefault(),
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 10),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onCompleteTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceOverlay.withValues(alpha: 0.64),
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.surfaceOverlay.withValues(alpha: 0.90)),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Icon(icon, color: iconFg, size: 32),
              ),
              const Gap(AppSpacing.md - 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const Gap(AppSpacing.xs - 2),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(color: iconFg, shape: BoxShape.circle),
                        ),
                        const Gap(AppSpacing.sm),
                        Expanded(
                          child: Text(
                            task.courseName.isEmpty ? '未分类' : task.courseName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(AppSpacing.sm + 2),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    dueLabel,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Gap(AppSpacing.md3),
                  Icon(Icons.notifications_none_rounded, color: colorScheme.onSurfaceVariant, size: 28),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TodayCompletedGroup extends StatelessWidget {
  const TodayCompletedGroup({
    super.key,
    required this.tasks,
    required this.onTap,
    required this.onCompleteTap,
    required this.isTaskTransitioningOut,
  });

  final List<Task> tasks;
  final void Function(Task task) onTap;
  final void Function(Task task) onCompleteTap;
  final bool Function(Task task) isTaskTransitioningOut;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOverlay.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.surfaceOverlay.withValues(alpha: 0.90)),
      ),
      child: Column(
        children: List.generate(tasks.length, (index) {
          final task = tasks[index];
          final isLast = index == tasks.length - 1;
          return Column(
            children: [
              _TodayCompletedItem(
                task: task,
                onTap: () => onTap(task),
                onCompleteTap: () => onCompleteTap(task),
                isTransitioningOut: isTaskTransitioningOut(task),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.92),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _TodayCompletedItem extends StatelessWidget {
  const _TodayCompletedItem({
    required this.task,
    required this.onTap,
    required this.onCompleteTap,
    required this.isTransitioningOut,
  });

  final Task task;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;
  final bool isTransitioningOut;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return SingleMotionBuilder(
      value: isTransitioningOut ? 0.0 : 1.0,
      from: 0.0,
      motion: const MaterialSpringMotion.standardEffectsDefault(),
      builder: (context, value, child) {
        return Opacity(opacity: value.clamp(0.0, 1.0), child: child);
      },
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onCompleteTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, color: colorScheme.primary, size: 24),
              ),
              const Gap(AppSpacing.md - 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium,
                    ),
                    Text(
                      task.courseName.isEmpty ? '未分类' : task.courseName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const Gap(AppSpacing.md3),
              Row(
                children: [
                  Text(
                    formatTaskSubtitle(task.dueAt),
                    style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                  ),
                  const Gap(AppSpacing.sm - 2),
                  Icon(Icons.chevron_right_rounded, size: 22, color: colorScheme.onSurfaceVariant),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TodaySharedTaskCard extends StatelessWidget {
  const TodaySharedTaskCard({
    super.key,
    required this.task,
    required this.onAdd,
    required this.onIgnore,
  });

  final SharedTask task;
  final VoidCallback onAdd;
  final VoidCallback onIgnore;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dueLabel = formatSharedDue(task.dueAt);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceOverlay.withValues(alpha: 0.64),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.surfaceOverlay.withValues(alpha: 0.90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            task.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium,
          ),
          const Gap(AppSpacing.sm - 2),
          Row(
            children: [
              Icon(Icons.groups_rounded, size: 16, color: colorScheme.tertiary),
              const Gap(AppSpacing.sm - 2),
              Expanded(
                child: Text(
                  task.spaceName.isEmpty ? '共享池' : task.spaceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                dueLabel,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Gap(AppSpacing.sm + 2),
          Row(
            children: [
              TextButton(
                onPressed: onIgnore,
                child: const Text('忽略'),
              ),
              const Gap(AppSpacing.sm),
              FilledButton(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                child: const Text('加入我的待办'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TodayProgressPanel extends StatelessWidget {
  const TodayProgressPanel({
    super.key,
    required this.done,
    required this.total,
    required this.progress,
    required this.todayPending,
    required this.sharedPending,
  });

  final int done;
  final int total;
  final double progress;
  final int todayPending;
  final int sharedPending;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 350;
        final ringSize = compact ? 132.0 : 176.0;
        final horizontalGap = compact ? 12.0 : 16.0;
        final dividerGap = compact ? 12.0 : 18.0;

        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: EdgeInsets.fromLTRB(18, compact ? 16 : 18, 18, compact ? 18 : 20),
              decoration: BoxDecoration(
                color: AppColors.surfaceOverlay.withValues(alpha: 0.42),
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(color: AppColors.surfaceOverlay.withValues(alpha: 0.74), width: 1.1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _ProgressRing(
                    done: done,
                    total: total,
                    progress: progress,
                    size: ringSize,
                  ),
                  Gap(horizontalGap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '今日进度',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Gap(AppSpacing.sm),
                        Text(
                          '继续加油，保持专注 ✨',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Gap(compact ? AppSpacing.md3 : AppSpacing.md - 2),
                        Row(
                          children: [
                            Expanded(
                              child: _CountBlock(
                                compact: compact,
                                icon: Icons.fact_check_rounded,
                                iconTint: colorScheme.primary,
                                iconBg: colorScheme.primaryContainer,
                                count: todayPending,
                                label: '今日待办',
                              ),
                            ),
                            Container(
                              width: 1,
                              height: compact ? 44 : 50,
                              margin: EdgeInsets.symmetric(horizontal: dividerGap),
                              color: colorScheme.outlineVariant,
                            ),
                            Expanded(
                              child: _CountBlock(
                                compact: compact,
                                icon: Icons.groups_rounded,
                                iconTint: colorScheme.tertiary,
                                iconBg: colorScheme.tertiaryContainer,
                                count: sharedPending,
                                label: '共享待办',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.done,
    required this.total,
    required this.progress,
    required this.size,
  });

  final int done;
  final int total;
  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(progress: progress),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$done',
                style: (textTheme.headlineLarge ?? AppTypography.headlineLarge).copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),
              const Gap(AppSpacing.sm - 2),
              Text(
                '/$total',
                style: (textTheme.bodySmall ?? AppTypography.bodySmall).copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final stroke = size.width * 0.085;
    final radius = (math.min(size.width, size.height) - stroke) / 2;

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = AppColors.borderSubtle;

    final fgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primaryHover, AppColors.primaryStrong],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    const start = -math.pi / 2;
    const sweepBase = math.pi * 2;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweepBase, false, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweepBase * progress.clamp(0.0, 1.0),
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) => oldDelegate.progress != progress;
}

class _CountBlock extends StatelessWidget {
  const _CountBlock({
    required this.compact,
    required this.icon,
    required this.iconTint,
    required this.iconBg,
    required this.count,
    required this.label,
  });

  final bool compact;
  final IconData icon;
  final Color iconTint;
  final Color iconBg;
  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        Container(
          width: compact ? 44 : 52,
          height: compact ? 44 : 52,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, color: iconTint, size: compact ? 22 : 27),
        ),
        Gap(compact ? AppSpacing.sm : AppSpacing.sm + 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.titleMedium ?? AppTypography.titleMedium).copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),
              Gap(compact ? AppSpacing.xs : AppSpacing.xs + 1),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.bodySmall ?? AppTypography.bodySmall).copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
