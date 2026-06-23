import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('capture overlay uses copy-only motor blur transition', () {
    final overlaySource = File(
      'lib/features/capture/presentation/widgets/capture_blocking_overlay.dart',
    ).readAsStringSync();
    final flowSource = File(
      'lib/features/capture/presentation/widgets/capture_flow.dart',
    ).readAsStringSync();
    final submissionSource = File(
      'lib/features/capture/presentation/widgets/_capture_flow_submission.dart',
    ).readAsStringSync();
    final blurredTransitionSource = File(
      'lib/shared/widgets/app_motion_blurred_transition.dart',
    ).readAsStringSync();
    final textPulseSource = File(
      'lib/shared/widgets/app_motion_text_pulse.dart',
    ).readAsStringSync();

    expect(overlaySource, contains('AppMotionBlurredTransition'));
    expect(overlaySource, isNot(contains('forceBlur: true')));
    expect(overlaySource, contains('AppMotionTextPulse'));
    expect(overlaySource, contains('_CaptureProcessingCopySwitcher'));
    final copySwitcherStart =
        overlaySource.indexOf('class _CaptureProcessingCopySwitcher');
    final pulseIndex = overlaySource.indexOf(
      'return AppMotionTextPulse(',
      copySwitcherStart,
    );
    final blurIndex = overlaySource.indexOf(
      'AppMotionBlurredTransition(',
      copySwitcherStart,
    );
    expect(pulseIndex, greaterThan(copySwitcherStart));
    expect(blurIndex, greaterThan(pulseIndex));
    expect(
      flowSource,
      contains('ValueNotifier<int> _processingOverlayFreezeSignal'),
    );
    expect(flowSource, contains('void _freezeProcessingOverlay()'));
    expect(submissionSource, contains('_freezeProcessingOverlay();'));
    expect(overlaySource, contains('freezeSignal'));
    expect(overlaySource, contains('addListener(_handleFreezeSignal)'));
    expect(overlaySource, contains('removeListener(_handleFreezeSignal)'));
    expect(overlaySource, contains('_timer?.cancel();'));
    expect(overlaySource, contains('maxLines: 1'));
    expect(blurredTransitionSource, contains('SingleMotionBuilder'));
    expect(blurredTransitionSource, contains('ImageFiltered'));
    expect(blurredTransitionSource, contains('ImageFilter.blur'));
    expect(
      blurredTransitionSource,
      contains('AppMotion.reduceExpensiveEffects(context)'),
    );
    expect(textPulseSource, contains('SingleMotionBuilder'));
    expect(textPulseSource, contains('State<AppMotionTextPulse>'));
    expect(textPulseSource, contains('didUpdateWidget'));
    expect(textPulseSource, contains('widget.pulseKey == oldWidget.pulseKey'));
    expect(textPulseSource, contains('AppMotion.textPulseMotion'));
    expect(textPulseSource, contains('Transform.translate'));
    expect(textPulseSource, contains('Transform.scale'));

    expect(
      overlaySource,
      isNot(contains('GlobalKey<_CaptureBlockingOverlayState>')),
    );
    expect(
      overlaySource,
      isNot(contains('Future<void> _completeBlockingOverlay()')),
    );
    expect(overlaySource, isNot(contains('Future<void> complete()')));
    expect(overlaySource, isNot(contains('Future<void>.delayed')));
    expect(overlaySource, isNot(contains('captureProgressComplete')));
    expect(overlaySource, isNot(contains('CircularProgressIndicator')));
    expect(overlaySource, isNot(contains('_CaptureBreathingAiBadge')));
    expect(overlaySource, isNot(contains('_CaptureProgressTrack')));
    expect(overlaySource, isNot(contains('_CaptureProgressNode')));
    expect(overlaySource, isNot(contains('_CaptureProgressLine')));
    expect(overlaySource, isNot(contains('_nodeCompleted')));
    expect(overlaySource, isNot(contains('_estimatedProgress')));
    expect(overlaySource, isNot(contains('captureProcessingStatusTrack')));
    expect(overlaySource, isNot(contains('captureProcessingStatusNode')));
    expect(overlaySource, isNot(contains('正在识别标题、截止时间和课程信息')));
    expect(overlaySource, isNot(contains('文本较长时需要更多时间，我正在继续整理')));
    expect(overlaySource, isNot(contains('正在从长文本中提取多个截止事项')));

    final firstPush =
        submissionSource.indexOf('final saved = await navigator.push<bool>');
    final firstClose = submissionSource.indexOf(
      'notifier.setProcessing(false);',
    );
    expect(firstClose, greaterThanOrEqualTo(0));
    expect(firstPush, greaterThan(firstClose));

    final secondPush =
        submissionSource.indexOf('final posted = await navigator.push<bool>');
    final secondClose = submissionSource.indexOf(
      'notifier.setProcessing(false);',
      firstClose + 1,
    );
    expect(secondClose, greaterThan(firstClose));
    expect(secondPush, greaterThan(secondClose));
  });
}
