import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('capture overlay uses copy-only motor blur transition', () {
    final source = File(
      'lib/features/capture/presentation/pages/capture_page.dart',
    ).readAsStringSync();
    final blurredTransitionSource = File(
      'lib/shared/widgets/app_motion_blurred_transition.dart',
    ).readAsStringSync();
    final textPulseSource = File(
      'lib/shared/widgets/app_motion_text_pulse.dart',
    ).readAsStringSync();

    expect(source, contains('AppMotionBlurredTransition'));
    expect(source, contains('forceBlur: true'));
    expect(source, contains('AppMotionTextPulse'));
    expect(source, contains('_CaptureProcessingCopySwitcher'));
    final copySwitcherStart =
        source.indexOf('class _CaptureProcessingCopySwitcher');
    final pulseIndex =
        source.indexOf('return AppMotionTextPulse(', copySwitcherStart);
    final blurIndex =
        source.indexOf('AppMotionBlurredTransition(', copySwitcherStart);
    expect(pulseIndex, greaterThan(copySwitcherStart));
    expect(blurIndex, greaterThan(pulseIndex));
    expect(
        source, contains('ValueNotifier<int> _processingOverlayFreezeSignal'));
    expect(source, contains('void _freezeProcessingOverlay()'));
    expect(source, contains('_freezeProcessingOverlay();'));
    expect(source, contains('freezeSignal'));
    expect(source, contains('addListener(_handleFreezeSignal)'));
    expect(source, contains('removeListener(_handleFreezeSignal)'));
    expect(source, contains('_timer?.cancel();'));
    expect(source, contains('maxLines: 1'));
    expect(blurredTransitionSource, contains('SingleMotionBuilder'));
    expect(blurredTransitionSource, contains('ImageFiltered'));
    expect(blurredTransitionSource, contains('ImageFilter.blur'));
    expect(textPulseSource, contains('SingleMotionBuilder'));
    expect(textPulseSource, contains('State<AppMotionTextPulse>'));
    expect(textPulseSource, contains('didUpdateWidget'));
    expect(textPulseSource, contains('widget.pulseKey == oldWidget.pulseKey'));
    expect(textPulseSource, contains('AppMotion.textPulseMotion'));
    expect(textPulseSource, contains('Transform.translate'));
    expect(textPulseSource, contains('Transform.scale'));

    expect(source, isNot(contains('GlobalKey<_CaptureBlockingOverlayState>')));
    expect(source, isNot(contains('Future<void> _completeBlockingOverlay()')));
    expect(source, isNot(contains('Future<void> complete()')));
    expect(source, isNot(contains('Future<void>.delayed')));
    expect(source, isNot(contains('captureProgressComplete')));
    expect(source, isNot(contains('CircularProgressIndicator')));
    expect(source, isNot(contains('_CaptureBreathingAiBadge')));
    expect(source, isNot(contains('_CaptureProgressTrack')));
    expect(source, isNot(contains('_CaptureProgressNode')));
    expect(source, isNot(contains('_CaptureProgressLine')));
    expect(source, isNot(contains('_nodeCompleted')));
    expect(source, isNot(contains('_estimatedProgress')));
    expect(source, isNot(contains('captureProcessingStatusTrack')));
    expect(source, isNot(contains('captureProcessingStatusNode')));
    expect(source, isNot(contains('正在识别标题、截止时间和课程信息')));
    expect(source, isNot(contains('文本较长时需要更多时间，我正在继续整理')));
    expect(source, isNot(contains('正在从长文本中提取多个截止事项')));

    final firstPush =
        source.indexOf('final saved = await navigator.push<bool>');
    final firstClose = source.indexOf(
      'notifier.setProcessing(false);',
    );
    expect(firstClose, greaterThanOrEqualTo(0));
    expect(firstPush, greaterThan(firstClose));

    final secondPush =
        source.indexOf('final posted = await navigator.push<bool>');
    final secondClose = source.indexOf(
      'notifier.setProcessing(false);',
      firstClose + 1,
    );
    expect(secondClose, greaterThan(firstClose));
    expect(secondPush, greaterThan(secondClose));
  });
}
