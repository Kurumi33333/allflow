import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_quick_add_section.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_round_icon_action.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_tokens.dart';
import 'package:figma_squircle/figma_squircle.dart';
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

  testWidgets('voice button can be disabled when recognition is unavailable',
      (tester) async {
    final controller = TextEditingController(text: '测试');
    var voiceTapCount = 0;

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
            voiceEnabled: false,
            voiceUnavailableMessage: '当前设备未安装或未启用系统语音识别',
            onVoiceTap: () => voiceTapCount += 1,
            onSubmit: () {},
          ),
        ),
      ),
    );

    expect(find.byTooltip('当前设备未安装或未启用系统语音识别'), findsOneWidget);
    final voiceButton = tester.widget<CaptureRoundIconAction>(
      find.byKey(const Key('captureQuickAddVoiceButton')),
    );
    expect(voiceButton.onPressed, isNull);

    await tester.tap(find.byKey(const Key('captureQuickAddVoiceButton')));
    await tester.pump();
    expect(voiceTapCount, 0);
  });

  testWidgets('input shell keeps larger smooth shape without border or shadows',
      (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CaptureQuickAddSection(
            isDark: false,
            hintText: '输入任务',
            submitText: '智能创建任务',
            emptyMessage: '请输入任务内容',
            controller: controller,
            focusNode: focusNode,
            onInputChanged: (_) {},
            recognitionHint: '',
            hasRecognizedDueAt: false,
            onVoiceTap: () {},
            onSubmit: () {},
          ),
        ),
      ),
    );

    ShapeDecoration inputDecoration() {
      return tester
          .widgetList<Container>(
            find.ancestor(
              of: find.byKey(const Key('captureQuickAddTextField')),
              matching: find.byType(Container),
            ),
          )
          .map((container) => container.decoration)
          .whereType<ShapeDecoration>()
          .single;
    }

    final idleDecoration = inputDecoration();
    expect(idleDecoration.shape, isA<SmoothRectangleBorder>());
    final idleShape = idleDecoration.shape as SmoothRectangleBorder;
    expect(CaptureTokens.quickAddRadius, greaterThan(AppRadius.sm));
    expect(CaptureTokens.quickAddRadius, lessThan(AppRadius.input));
    expect(
      CaptureTokens.quickAddRadius,
      lessThan(CaptureTokens.quickAddHeight / 2),
    );
    expect(idleShape.borderRadius.topLeft.x, CaptureTokens.quickAddRadius);
    expect(idleShape.side, BorderSide.none);
    expect(idleDecoration.shadows, isNull);

    focusNode.requestFocus();
    await tester.pump();

    final focusedShape = inputDecoration().shape as SmoothRectangleBorder;
    expect(focusedShape.side, BorderSide.none);
    expect(inputDecoration().shadows, isNull);
  });
}
