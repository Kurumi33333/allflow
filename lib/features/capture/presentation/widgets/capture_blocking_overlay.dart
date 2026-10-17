import 'dart:async';

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_tokens.dart';
import 'package:allflow/shared/widgets/app_motion_blurred_transition.dart';
import 'package:allflow/shared/widgets/app_motion_text_pulse.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

class CaptureBlockingOverlay extends StatefulWidget {
  const CaptureBlockingOverlay({
    super.key,
    required this.isDark,
    required this.freezeSignal,
    this.compact = false,
    this.onCancel,
  });

  final bool isDark;
  final ValueListenable<int> freezeSignal;
  final bool compact;
  final VoidCallback? onCancel;

  @override
  State<CaptureBlockingOverlay> createState() => _CaptureBlockingOverlayState();
}

class _CaptureBlockingOverlayState extends State<CaptureBlockingOverlay> {
  static const double _cardWidth = 300;
  static const double _cardRadius = 24;
  static const int _stageOneEndSeconds = 3;
  static const int _stageTwoEndSeconds = 6;
  static const int _stageThreeEndSeconds = 9;
  late final DateTime _startedAt;
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    widget.freezeSignal.addListener(_handleFreezeSignal);
    _startedAt = DateTime.now();
    _timer =
        Timer.periodic(CaptureTokens.processingOverlayTickInterval, (timer) {
      if (!mounted) return;
      setState(() {
        final tickElapsed =
            CaptureTokens.processingOverlayTickInterval * timer.tick;
        final wallElapsed = DateTime.now().difference(_startedAt);
        _elapsed = wallElapsed > tickElapsed ? wallElapsed : tickElapsed;
      });
    });
  }

  @override
  void didUpdateWidget(covariant CaptureBlockingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(widget.freezeSignal, oldWidget.freezeSignal)) return;
    oldWidget.freezeSignal.removeListener(_handleFreezeSignal);
    widget.freezeSignal.addListener(_handleFreezeSignal);
  }

  @override
  void dispose() {
    widget.freezeSignal.removeListener(_handleFreezeSignal);
    _timer?.cancel();
    super.dispose();
  }

  void _handleFreezeSignal() {
    _timer?.cancel();
    _timer = null;
  }

  int get _stageIndex {
    final seconds = _elapsed.inSeconds;
    if (seconds < _stageOneEndSeconds) return 0;
    if (seconds < _stageTwoEndSeconds) return 1;
    if (seconds < _stageThreeEndSeconds) return 2;
    return 3;
  }

  String get _statusText {
    return switch (_stageIndex) {
      0 => '正在识别任务信息',
      1 => '正在拆分多项任务',
      2 => '正在提取截止事项',
      _ => '解析时间较长，请稍候',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurface,
        );
    if (widget.compact) {
      return ColoredBox(
        color: widget.isDark
            ? AppColors.darkSurfaceRaised
            : AppColors.surfaceRaised,
        // The compact overlay covers the single-row quick-add composer, so the
        // status and cancel action sit side by side to fit its height.
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: _CaptureProcessingCopySwitcher(
                  stageIndex: _stageIndex,
                  statusText: _statusText,
                  textStyle: titleStyle,
                  blurred: false,
                ),
              ),
              if (widget.onCancel != null) ...[
                const SizedBox(width: AppSpacing.xs2),
                AppButton(
                  key: const Key('captureCancelParsingButton'),
                  onPressed: widget.onCancel,
                  label: context.l10n.commonCancel,
                  variant: AppActionVariant.tertiary,
                  size: AppActionSize.sm,
                  expand: false,
                  backgroundColor: Colors.transparent,
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Stack(
      children: [
        ModalBarrier(
          dismissible: false,
          color: Colors.black.withValues(alpha: 0.36),
        ),
        Center(
          child: Container(
            width: _cardWidth,
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: ShapeDecoration(
              color: widget.isDark
                  ? colorScheme.surfaceContainerHigh
                  : AppColors.surfaceRaised,
              shape: AppShapes.smoothRect(_cardRadius),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CaptureProcessingCopySwitcher(
                  stageIndex: _stageIndex,
                  statusText: _statusText,
                  textStyle: titleStyle,
                  blurred: true,
                ),
                if (widget.onCancel != null) ...[
                  const SizedBox(height: AppSpacing.xs2),
                  AppButton(
                    key: const Key('captureCancelParsingButton'),
                    onPressed: widget.onCancel,
                    label: context.l10n.commonCancel,
                    variant: AppActionVariant.tertiary,
                    size: AppActionSize.sm,
                    expand: false,
                    backgroundColor: Colors.transparent,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CaptureProcessingCopySwitcher extends StatelessWidget {
  const _CaptureProcessingCopySwitcher({
    required this.stageIndex,
    required this.statusText,
    required this.textStyle,
    required this.blurred,
  });

  final int stageIndex;
  final String statusText;
  final TextStyle? textStyle;
  final bool blurred;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      key: ValueKey<int>(stageIndex),
      statusText,
      style: textStyle,
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
    );
    return AppMotionTextPulse(
      pulseKey: stageIndex,
      child: blurred
          ? AppMotionBlurredTransition(
              transitionKey: stageIndex,
              alignment: AlignmentDirectional.center,
              child: text,
            )
          : text,
    );
  }
}
