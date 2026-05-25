import 'package:allflow/features/capture/presentation/widgets/capture_quick_add_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows recognition hint and handles voice tap', (tester) async {
    final controller = TextEditingController(text: '明天下午3点提交作业');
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
            recognitionHint: '已识别时间：05-26 15:00',
            hasRecognizedDueAt: true,
            onVoiceTap: () => voiceTapped = true,
            onSubmit: () {},
          ),
        ),
      ),
    );

    expect(find.text('已识别时间：05-26 15:00'), findsOneWidget);
    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.autofocus, isTrue);
    await tester.tap(find.byIcon(Icons.mic_none_outlined));
    await tester.pump();
    expect(voiceTapped, isTrue);
  });
}
