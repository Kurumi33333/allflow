import 'package:allflow/features/capture/presentation/services/capture_time_rule_parser.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_highlight_text_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('highlighting stays idle while Chinese IME is composing',
      (tester) async {
    final controller = CaptureHighlightTextController();
    addTearDown(controller.dispose);

    controller.value = const TextEditingValue(
      text: '明天下午提交报告',
      selection: TextSelection.collapsed(offset: 4),
      composing: TextRange(start: 2, end: 4),
    );
    controller.updateMatchedSpans(const [
      CaptureMatchedSpan(start: 0, end: 2, text: '明天', type: 'relative_day'),
      CaptureMatchedSpan(start: 2, end: 4, text: '下午', type: 'daypart'),
    ]);

    late BuildContext buildContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            buildContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final span = controller.buildTextSpan(
      context: buildContext,
      style: const TextStyle(color: Colors.black),
      withComposing: true,
    );

    expect(span.toPlainText(), '明天下午提交报告');
    expect(_containsHighlightBackground(span), isFalse);
  });

  test('matched span updates do not notify while Chinese IME is composing', () {
    final controller = CaptureHighlightTextController();
    addTearDown(controller.dispose);
    var notifyCount = 0;
    controller.addListener(() => notifyCount += 1);

    controller.value = const TextEditingValue(
      text: '今天提交报告',
      selection: TextSelection.collapsed(offset: 2),
      composing: TextRange(start: 0, end: 2),
    );
    notifyCount = 0;

    final changed = controller.updateMatchedSpans(const [
      CaptureMatchedSpan(start: 0, end: 2, text: '今天', type: 'relative_day'),
    ]);

    expect(changed, isFalse);
    expect(notifyCount, 0);
  });
}

bool _containsHighlightBackground(InlineSpan span) {
  if (span is TextSpan) {
    if (span.style?.backgroundColor != null) {
      return true;
    }
    return span.children?.any(_containsHighlightBackground) ?? false;
  }
  return false;
}
