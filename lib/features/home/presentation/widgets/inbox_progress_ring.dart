import 'dart:math' as math;

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_panel_tokens.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class InboxProgressRing extends StatelessWidget {
  const InboxProgressRing({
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
    final colors = AppColors.of(context);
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
            painter: _RingPainter(
              progress: progress,
              trackColor: colors.borderSubtle,
              primaryColor: colors.primary,
              primaryStrongColor: colors.primaryStrong,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$percent%',
                  style: (textTheme.titleMedium ?? AppTypography.titleMedium)
                      .copyWith(
                    fontWeight: FontWeight.w500,
                    height: InboxProgressPanelTokens.ringTextHeight,
                  ),
                ),
                const Gap(AppSpacing.xs),
                Text(
                  '$done/$total 已完成',
                  style:
                      (textTheme.labelSmall ?? AppTypography.caption).copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.primaryColor,
    required this.primaryStrongColor,
  });

  final double progress;
  final Color trackColor;
  final Color primaryColor;
  final Color primaryStrongColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final stroke = size.width * InboxProgressPanelTokens.ringStrokeFactor;
    final radius = (math.min(size.width, size.height) - stroke) / 2;

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = trackColor;

    final fgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryColor, primaryStrongColor],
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
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.primaryStrongColor != primaryStrongColor;
}
