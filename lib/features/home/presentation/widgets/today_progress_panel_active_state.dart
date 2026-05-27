import 'dart:math' as math;

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/today_progress_panel_tokens.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class TodayProgressPanelActiveState extends StatelessWidget {
  const TodayProgressPanelActiveState({
    super.key,
    required this.compact,
    required this.ringSize,
    required this.done,
    required this.total,
    required this.progress,
    required this.todayPending,
    required this.sharedPending,
    required this.subtitle,
  });

  final bool compact;
  final double ringSize;
  final int done;
  final int total;
  final double progress;
  final int todayPending;
  final int sharedPending;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        TodayProgressRing(
          done: done,
          total: total,
          progress: progress,
          size: ringSize,
        ),
        Gap(compact
            ? TodayProgressPanelTokens.compactHorizontalGap
            : TodayProgressPanelTokens.regularHorizontalGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '今日进度',
                style:
                    (textTheme.titleLarge ?? AppTypography.titleLarge).copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(AppSpacing.xs),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: TodayProgressCountBlock(
                      compact: compact,
                      icon: AppIcons.fact_check_rounded,
                      iconTint: colorScheme.primary,
                      iconBg: colorScheme.primaryContainer,
                      count: todayPending,
                      label: '今日待办',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: compact
                        ? TodayProgressPanelTokens.compactDividerHeight
                        : TodayProgressPanelTokens.regularDividerHeight,
                    margin: EdgeInsets.symmetric(
                      horizontal: compact
                          ? TodayProgressPanelTokens.compactDividerGap
                          : TodayProgressPanelTokens.regularDividerGap,
                    ),
                    color: colorScheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                  Expanded(
                    child: TodayProgressCountBlock(
                      compact: compact,
                      icon: AppIcons.groups_rounded,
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
    );
  }
}

class TodayProgressRing extends StatelessWidget {
  const TodayProgressRing({
    super.key,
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
    final percent =
        total <= 0 ? 0 : ((done / total) * 100).round().clamp(0, 100);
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
                '$percent%',
                style:
                    (textTheme.headlineMedium ?? AppTypography.headlineMedium)
                        .copyWith(
                  fontWeight: FontWeight.w600,
                  height: TodayProgressPanelTokens.ringTextHeight,
                ),
              ),
              const Gap(AppSpacing.sm),
              Text(
                '$done/$total 已完成',
                style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                  color: AppColors.textSecondary,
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
    final stroke = size.width * TodayProgressPanelTokens.ringStrokeFactor;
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
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweepBase,
      false,
      bgPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweepBase * progress.clamp(0.0, 1.0),
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class TodayProgressCountBlock extends StatelessWidget {
  const TodayProgressCountBlock({
    super.key,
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
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final iconSize = compact ? AppSpacing.md : AppSpacing.md3 + AppSpacing.xs;
    final iconCircle = compact
        ? TodayProgressPanelTokens.compactCountIconCircle
        : TodayProgressPanelTokens.regularCountIconCircle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: iconCircle,
              height: iconCircle,
              decoration: BoxDecoration(
                color: iconBg.withValues(
                  alpha: TodayProgressPanelTokens.countIconBackgroundOpacity,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: iconTint.withValues(
                  alpha: TodayProgressPanelTokens.countIconOpacity,
                ),
                size: iconSize,
              ),
            ),
            const Gap(AppSpacing.sm),
            Expanded(
              child: Text(
                '$count',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (textTheme.titleLarge ?? AppTypography.titleLarge).copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),
            ),
          ],
        ),
        const Gap(AppSpacing.xs),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
