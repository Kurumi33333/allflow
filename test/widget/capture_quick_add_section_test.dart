import 'package:allflow/features/capture/presentation/widgets/capture_quick_add_section.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_round_icon_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('submit button is disabled when input is empty', (tester) async {
    final controller = TextEditingController();
    var submitCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CaptureQuickAddSection(
            isDark: false,
            hintText: '输入任务',
            submitText: '智能创建任务',
            emptyMessage: '请输入任务内容',
            controller: controller,
            onInputChanged: (_) {},
            recognitionHint: '',
            hasRecognizedDueAt: false,
            onVoiceTap: () {},
            onSubmit: () => submitCount += 1,
          ),
        ),
      ),
    );

    final submitButton = tester.widget<CaptureRoundIconAction>(
      find.byKey(const Key('captureQuickAddSubmitButton')),
    );
    expect(submitButton.onPressed, isNull);

    await tester.tap(find.byKey(const Key('captureQuickAddSubmitButton')));
    await tester.pump();
    expect(submitCount, 0);

    await tester.enterText(
      find.byKey(const Key('captureQuickAddTextField')),
      '明天下午3点提交作业',
    );
    await tester.pump();

    final enabledSubmitButton = tester.widget<CaptureRoundIconAction>(
      find.byKey(const Key('captureQuickAddSubmitButton')),
    );
    expect(enabledSubmitButton.onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('captureQuickAddSubmitButton')));
    await tester.pump();
    expect(submitCount, 1);
  });

  testWidgets('voice button triggers callback and keeps semantics tooltips',
      (tester) async {
    final controller = TextEditingController(text: '测试');
    var voiceTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CaptureQuickAddSection(
            isDark: false,
            hintText: '输入任务',
            submitText: '智能创建任务',
            emptyMessage: '请输入任务内容',
            controller: controller,
            onInputChanged: (_) {},
            recognitionHint: '',
            hasRecognizedDueAt: false,
            onVoiceTap: () => voiceTapped = true,
            onSubmit: () {},
          ),
        ),
      ),
    );

    expect(find.byTooltip('语音输入'), findsOneWidget);
    expect(find.byTooltip('提交任务'), findsOneWidget);

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    expect(voiceTapped, isTrue);
  });
}
