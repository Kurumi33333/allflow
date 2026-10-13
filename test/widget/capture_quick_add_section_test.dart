import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_quick_add_section.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_round_icon_action.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  testWidgets('attachment menu does not take focus from the input',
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
    await tester.pump();
    focusNode.requestFocus();
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
    expect(FocusManager.instance.primaryFocus, focusNode);
    final attachmentMenu = tester.widget<AppHeaderRoundMenuAction>(
      find.byKey(const Key('captureQuickAddAttachmentButton')),
    );
    expect(attachmentMenu.placement, AppHeaderRoundMenuPlacement.above);

    await tester.tap(find.byTooltip('添加附件'));
    await tester.pumpAndSettle();

    expect(focusNode.hasFocus, isTrue);
    expect(FocusManager.instance.primaryFocus, focusNode);
    expect(find.text('拍照'), findsOneWidget);
    expect(find.text('相册'), findsOneWidget);

    await tester.tap(find.text('拍照'));
    await tester.pumpAndSettle();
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

    BoxConstraints inputConstraints() {
      return tester
          .widgetList<Container>(
            find.ancestor(
              of: find.byKey(const Key('captureQuickAddTextField')),
              matching: find.byType(Container),
            ),
          )
          .map((container) => container.constraints)
          .whereType<BoxConstraints>()
          .single;
    }

    final idleDecoration = inputDecoration();
    final constraints = inputConstraints();
    expect(constraints.minHeight, CaptureTokens.quickAddHeight);
    expect(constraints.maxHeight, CaptureTokens.quickAddMaxHeight);
    expect(idleDecoration.shape, isA<SmoothRectangleBorder>());
    final idleShape = idleDecoration.shape as SmoothRectangleBorder;
    expect(CaptureTokens.quickAddRadius, greaterThan(AppRadius.sm));
    expect(CaptureTokens.quickAddRadius, greaterThan(AppRadius.input));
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

  testWidgets('compact input content is vertically centered in shell',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CaptureQuickAddSection(
              isDark: true,
              hintText: '快速添加，例如：明天提交方案',
              submitText: '智能创建任务',
              emptyMessage: '请输入任务内容',
              controller: controller,
              onInputChanged: (_) {},
              recognitionHint: '',
              hasRecognizedDueAt: false,
              onVoiceTap: () {},
              onSubmit: () {},
            ),
          ),
        ),
      ),
    );

    final shellRect = tester.getRect(
      find
          .ancestor(
            of: find.byKey(const Key('captureQuickAddTextField')),
            matching: find.byType(Container),
          )
          .first,
    );
    final textFieldRect = tester.getRect(
      find.byKey(const Key('captureQuickAddTextField')),
    );
    final voiceRect = tester.getRect(
      find.byKey(const Key('captureQuickAddVoiceButton')),
    );
    final submitRect = tester.getRect(
      find.byKey(const Key('captureQuickAddSubmitButton')),
    );

    expect(shellRect.height, CaptureTokens.quickAddHeight);
    expect((textFieldRect.center.dy - shellRect.center.dy).abs(), lessThan(1));
    expect((voiceRect.center.dy - shellRect.center.dy).abs(), lessThan(1));
    expect((submitRect.center.dy - shellRect.center.dy).abs(), lessThan(1));
  });

  testWidgets('input supports bounded multiline text', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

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
            onSubmit: () {},
          ),
        ),
      ),
    );

    final field = tester.widget<TextField>(
      find.byKey(const Key('captureQuickAddTextField')),
    );
    expect(field.keyboardType, TextInputType.multiline);
    expect(field.minLines, 1);
    expect(field.maxLines, isNull);
    expect(field.maxLength, CaptureTokens.quickAddMaxInputLength);
    expect(
      field.inputFormatters?.whereType<LengthLimitingTextInputFormatter>(),
      isNotEmpty,
    );

    await tester.enterText(
      find.byKey(const Key('captureQuickAddTextField')),
      '字' * (CaptureTokens.quickAddMaxInputLength + 8),
    );
    await tester.pump();
    expect(controller.text.length, CaptureTokens.quickAddMaxInputLength);

    final expandedField = tester.widget<TextField>(
      find.byKey(const Key('captureQuickAddTextField')),
    );
    expect(expandedField.maxLines, isNull);
  });

  testWidgets('input removes object replacement clipboard placeholders',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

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
            onSubmit: () {},
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('captureQuickAddTextField')),
      '\u0016\uFFFC\uFFFD各位同学注意一下，明天早上8:10前交作业',
    );
    await tester.pump();

    expect(controller.text, '各位同学注意一下，明天早上8:10前交作业');
  });

  testWidgets('input shell keeps stable layout when text expands',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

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
            onSubmit: () {},
          ),
        ),
      ),
    );

    Object shellChild() {
      return tester
          .widgetList<Container>(
            find.ancestor(
              of: find.byKey(const Key('captureQuickAddTextField')),
              matching: find.byType(Container),
            ),
          )
          .where((container) => container.decoration is ShapeDecoration)
          .single
          .child!;
    }

    expect(shellChild(), isA<Column>());

    await tester.enterText(
      find.byKey(const Key('captureQuickAddTextField')),
      '各位同学注意一下，期末阶段事情比较多，请大家认真看完这条通知。\n明天早上8:10之前请把作业写完。',
    );
    await tester.pump();

    expect(shellChild(), isA<Column>());
    expect(controller.text, contains('期末阶段事情比较多'));
  });
}
