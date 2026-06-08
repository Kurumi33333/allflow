import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class InboxTaskCheckbox extends StatelessWidget {
  const InboxTaskCheckbox({
    super.key,
    required this.checked,
    this.progress,
    this.borderColor = AppColors.borderStrong,
    this.checkColor = AppColors.completedIcon,
    this.fillColor,
  });

  final bool checked;
  final double? progress;
  final Color borderColor;
  final Color checkColor;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    if (progress != null || AppMotion.systemReduced(context)) {
      return _InboxTaskCheckboxPaint(
        progress: progress ?? (checked ? 1.0 : 0.0),
        borderColor: borderColor,
        checkColor: checkColor,
        fillColor: fillColor,
      );
    }

    return SingleMotionBuilder(
      motion: AppMotion.taskInteractiveMotion(context),
      value: checked ? AppMotion.visibleProgress : AppMotion.hiddenProgress,
      builder: (context, progress, child) {
        return _InboxTaskCheckboxPaint(
          progress: progress,
          borderColor: borderColor,
          checkColor: checkColor,
          fillColor: fillColor,
        );
      },
    );
  }
}

class _InboxTaskCheckboxPaint extends StatelessWidget {
  const _InboxTaskCheckboxPaint({
    required this.progress,
    required this.borderColor,
    required this.checkColor,
    required this.fillColor,
  });

  final double progress;
  final Color borderColor;
  final Color checkColor;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final effectiveProgress =
        progress.clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress);

    return SizedBox(
      width: InboxTaskRowTokens.checkboxVisualSize,
      height: InboxTaskRowTokens.checkboxVisualSize,
      child: CustomPaint(
        painter: _InboxTaskCheckboxPainter(
          progress: effectiveProgress,
          borderColor: borderColor,
          checkColor: checkColor,
          fillColor: fillColor,
        ),
      ),
    );
  }
}

class _InboxTaskCheckboxPainter extends CustomPainter {
  const _InboxTaskCheckboxPainter({
    required this.progress,
    required this.borderColor,
    required this.checkColor,
    required this.fillColor,
  });

  final double progress;
  final Color borderColor;
  final Color checkColor;
  final Color? fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = AppSpacing.checkboxStroke;
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final shape = AppShapes.smoothRect(
      InboxTaskRowTokens.checkboxCornerRadius,
      side: BorderSide(width: strokeWidth),
    );
    final outerPath = shape.getOuterPath(rect);
    final innerPath = shape.getInnerPath(rect);
    final borderPath = Path.combine(
      PathOperation.difference,
      outerPath,
      innerPath,
    );
    final borderPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = borderColor;

    if (progress > 0 && fillColor != null) {
      final fillPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = fillColor!;
      canvas.drawPath(outerPath, fillPaint);
    }

    canvas.drawPath(borderPath, borderPaint);

    if (progress <= 0) return;

    final checkPath = Path()
      ..moveTo(
        size.width * InboxTaskRowTokens.checkboxCheckStartXFactor,
        size.height * InboxTaskRowTokens.checkboxCheckStartYFactor,
      )
      ..lineTo(
        size.width * InboxTaskRowTokens.checkboxCheckMidXFactor,
        size.height * InboxTaskRowTokens.checkboxCheckMidYFactor,
      )
      ..lineTo(
        size.width * InboxTaskRowTokens.checkboxCheckEndXFactor,
        size.height * InboxTaskRowTokens.checkboxCheckEndYFactor,
      );

    final metric = checkPath.computeMetrics().first;
    final visible = metric.extractPath(0, metric.length * progress);
    final checkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = InboxTaskRowTokens.checkboxCheckStrokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = checkColor;
    canvas.drawPath(visible, checkPaint);
  }

  @override
  bool shouldRepaint(covariant _InboxTaskCheckboxPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.checkColor != checkColor ||
        oldDelegate.fillColor != fillColor;
  }
}
