import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

/// The animated checkbox a pending task row plays while it is being
/// completed: the fill sweeps in and a small burst rings out.
Widget pendingTaskCompletionCheckbox({
  required double progress,
  required double pressScale,
  required bool unchecking,
}) {
  return InboxTaskCheckbox(
    checked: progress >= 1,
    completionProgress: progress,
    unchecking: unchecking,
    pressScale: pressScale,
    showCompletionBurst: !unchecking && progress > 0,
    borderColor: AppColors.borderStrong,
    checkColor: Colors.white,
    fillColor: AppColors.completedIcon,
  );
}

class InboxTaskCheckbox extends StatelessWidget {
  const InboxTaskCheckbox({
    super.key,
    required this.checked,
    this.progress,
    this.completionProgress,
    this.unchecking = false,
    this.pressScale = 1,
    this.showCompletionBurst = false,
    this.borderColor = AppColors.borderStrong,
    this.checkColor = AppColors.completedIcon,
    this.fillColor,
  });

  final bool checked;
  final double? progress;
  final double? completionProgress;
  final bool unchecking;
  final double pressScale;
  final bool showCompletionBurst;
  final Color borderColor;
  final Color checkColor;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    if (completionProgress != null) {
      return _InboxTaskCheckboxPaint(
        progress: completionProgress!,
        animated: true,
        borderColor: borderColor,
        checkColor: checkColor,
        fillColor: fillColor,
        pressScale: pressScale,
        unchecking: unchecking,
        showCompletionBurst: showCompletionBurst,
      );
    }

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
      builder: (context, value, child) {
        return _InboxTaskCheckboxPaint(
          progress: value,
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
    this.animated = false,
    this.pressScale = 1,
    this.unchecking = false,
    this.showCompletionBurst = false,
  });

  final double progress;
  final Color borderColor;
  final Color checkColor;
  final Color? fillColor;
  final bool animated;
  final double pressScale;
  final bool unchecking;
  final bool showCompletionBurst;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: InboxTaskRowTokens.checkboxVisualSize,
      height: InboxTaskRowTokens.checkboxVisualSize,
      child: CustomPaint(
        painter: _InboxTaskCheckboxPainter(
          progress: progress.clamp(0.0, 1.0).toDouble(),
          borderColor: borderColor,
          checkColor: checkColor,
          fillColor: fillColor,
          animated: animated,
          pressScale: pressScale,
          unchecking: unchecking,
          showCompletionBurst: showCompletionBurst,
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
    required this.animated,
    required this.pressScale,
    required this.unchecking,
    required this.showCompletionBurst,
  });

  final double progress;
  final Color borderColor;
  final Color checkColor;
  final Color? fillColor;
  final bool animated;
  final double pressScale;
  final bool unchecking;
  final bool showCompletionBurst;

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

    if (!animated) {
      _paintStatic(canvas, size, outerPath, borderPath);
      return;
    }

    _paintAnimation(canvas, size, rect, outerPath, borderPath);
  }

  void _paintStatic(
    Canvas canvas,
    Size size,
    Path outerPath,
    Path borderPath,
  ) {
    if (progress > 0 && fillColor != null) {
      canvas.drawPath(
        outerPath,
        Paint()
          ..style = PaintingStyle.fill
          ..color = fillColor!,
      );
    }
    canvas.drawPath(
      borderPath,
      Paint()
        ..style = PaintingStyle.fill
        ..color = borderColor,
    );
    if (progress > 0) _paintCheck(canvas, size, progress);
  }

  void _paintAnimation(
    Canvas canvas,
    Size size,
    Rect rect,
    Path outerPath,
    Path borderPath,
  ) {
    final settleScale = showCompletionBurst && !unchecking
        ? _settleScale(progress)
        : AppMotion.restScale;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(settleScale * pressScale);
    canvas.translate(-size.width / 2, -size.height / 2);

    if (showCompletionBurst && !unchecking) {
      _paintBurst(canvas, size, rect);
    }

    final effectiveFill = fillColor ?? AppColors.completedIcon;
    final elapsed = unchecking ? 1 - progress : progress;
    final fillScale = unchecking
        ? 1 -
            0.88 *
                _clamp01(elapsed *
                    AppMotion.checkboxUncheck.inMilliseconds /
                    AppMotion.checkboxFill.inMilliseconds)
        : 0.12 +
            0.88 *
                _fillCurve(elapsed *
                    AppMotion.checkComplete.inMilliseconds /
                    AppMotion.checkboxFill.inMilliseconds);
    final fillOpacity = unchecking
        ? 1 -
            _clamp01(elapsed *
                AppMotion.checkboxUncheck.inMilliseconds /
                AppMotion.checkboxPress.inMilliseconds)
        : _clamp01(elapsed *
            AppMotion.checkComplete.inMilliseconds /
            AppMotion.checkboxPress.inMilliseconds);
    if (fillOpacity > 0) {
      _drawScaledPath(
        canvas,
        outerPath,
        fillScale,
        Paint()
          ..style = PaintingStyle.fill
          ..color = effectiveFill.withValues(alpha: fillOpacity),
        size,
      );
    }

    final borderProgress = unchecking
        ? _clamp01(elapsed *
            AppMotion.checkboxUncheck.inMilliseconds /
            AppMotion.checkboxBorder.inMilliseconds)
        : _clamp01(elapsed *
            AppMotion.checkComplete.inMilliseconds /
            AppMotion.checkboxBorder.inMilliseconds);
    canvas.drawPath(
      borderPath,
      Paint()
        ..style = PaintingStyle.fill
        ..color = unchecking
            ? Color.lerp(effectiveFill, borderColor, borderProgress)!
            : Color.lerp(borderColor, effectiveFill, borderProgress)!,
    );

    final checkProgress = unchecking
        ? 1 -
            _clamp01(elapsed *
                AppMotion.checkboxUncheck.inMilliseconds /
                AppMotion.checkboxStroke.inMilliseconds)
        : _checkProgress(elapsed);
    if (checkProgress > 0) _paintCheck(canvas, size, checkProgress);
    canvas.restore();
  }

  void _paintBurst(Canvas canvas, Size size, Rect rect) {
    final accent = fillColor ?? AppColors.completedIcon;
    final elapsedMs = progress * AppMotion.checkComplete.inMilliseconds;
    final ringProgress = _clamp01(
      elapsedMs / AppMotion.checkboxRing.inMilliseconds,
    );
    if (ringProgress < 1) {
      final curve = const Cubic(0.17, 0.7, 0.29, 1).transform(ringProgress);
      final ringScale = 0.67 + 1.03 * curve;
      final ringOpacity = ringProgress <= 0.7
          ? 0.66 - 0.41 * _segmentCurve(ringProgress / 0.7)
          : 0.25 * (1 - _segmentCurve((ringProgress - 0.7) / 0.3));
      if (ringOpacity > 0) {
        final ringRect = Rect.fromCenter(
          center: rect.center,
          width: (rect.width + AppSpacing.sm) * ringScale,
          height: (rect.height + AppSpacing.sm) * ringScale,
        );
        final ringPath = AppShapes.smoothRect(
          InboxTaskRowTokens.checkboxCornerRadius + AppSpacing.xs,
        ).getOuterPath(ringRect);
        canvas.drawPath(
          ringPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = AppSpacing.micro
            ..color = accent.withValues(alpha: ringOpacity),
        );
      }
    }

    _paintSpark(canvas, size, accent, -24, -19, 0);
    _paintSpark(
      canvas,
      size,
      accent,
      24,
      -16,
      AppMotion.checkboxSparkDelayTwo.inMilliseconds,
    );
    _paintSpark(
      canvas,
      size,
      accent,
      7,
      26,
      AppMotion.checkboxSparkDelayThree.inMilliseconds,
    );
  }

  void _paintSpark(
    Canvas canvas,
    Size size,
    Color accent,
    double x,
    double y,
    int delayMs,
  ) {
    final elapsedMs = progress * AppMotion.checkComplete.inMilliseconds;
    final local = _clamp01(
      (elapsedMs - delayMs) / AppMotion.checkboxBurst.inMilliseconds,
    );
    if (local <= 0.15) return;
    final opacity = local <= 0.4
        ? 0.8 * _segmentCurve((local - 0.15) / 0.25)
        : 0.8 * (1 - _segmentCurve((local - 0.4) / 0.6));
    if (opacity <= 0) return;
    final travel = _segmentCurve(local);
    final sparkSize = AppSpacing.xs2 * (0.3 + 0.1 * local);
    canvas.drawCircle(
      Offset(size.width / 2 + x * travel, size.height / 2 + y * travel),
      sparkSize / 2,
      Paint()..color = accent.withValues(alpha: opacity),
    );
  }

  void _paintCheck(Canvas canvas, Size size, double progress) {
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
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = InboxTaskRowTokens.checkboxCheckStrokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = checkColor,
    );
  }

  void _drawScaledPath(
    Canvas canvas,
    Path path,
    double scale,
    Paint paint,
    Size size,
  ) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-size.width / 2, -size.height / 2);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  double _checkProgress(double value) {
    final elapsed = value * AppMotion.checkComplete.inMilliseconds;
    final start = AppMotion.checkboxStrokeDelay.inMilliseconds;
    final duration = AppMotion.checkboxStroke.inMilliseconds;
    return const Cubic(0.25, 0.1, 0.12, 1)
        .transform(_clamp01((elapsed - start) / duration));
  }

  double _fillCurve(double value) =>
      const Cubic(0.18, 0.84, 0.25, 1.15).transform(_clamp01(value));

  double _settleScale(double value) {
    final elapsed = value * AppMotion.checkComplete.inMilliseconds;
    final t = _clamp01(elapsed / AppMotion.checkboxSettle.inMilliseconds);
    if (t <= 0.18) return 0.85;
    if (t <= 0.63) return 0.85 + 0.27 * _segmentCurve((t - 0.18) / 0.45);
    if (t <= 0.82) return 1.12 - 0.15 * _segmentCurve((t - 0.63) / 0.19);
    return 0.97 + 0.03 * _segmentCurve((t - 0.82) / 0.18);
  }

  double _segmentCurve(double value) =>
      const Cubic(0.2, 0.72, 0.28, 1).transform(_clamp01(value));

  double _clamp01(double value) => value.clamp(0.0, 1.0).toDouble();

  @override
  bool shouldRepaint(covariant _InboxTaskCheckboxPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.checkColor != checkColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.animated != animated ||
        oldDelegate.pressScale != pressScale ||
        oldDelegate.unchecking != unchecking ||
        oldDelegate.showCompletionBurst != showCompletionBurst;
  }
}
