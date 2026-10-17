import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_source_summary.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('long source text is collapsed behind a preview action',
      (tester) async {
    const longSource = '各位同学注意一下，期末阶段事情比较多，请大家认真看完这条通知。'
        '明天早上8:10之前请把Java作业写完，纸质版交给学习委员。'
        '本周三晚上20:00前，每个小组把课程设计选题发到班级群。';

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ReviewDraftsSourceSummary(
            isDark: true,
            title: '原始内容摘要',
            sourceText: longSource,
          ),
        ),
      ),
    );

    final preview = tester.widget<Text>(find.text(longSource));
    expect(preview.maxLines, 2);
    expect(preview.overflow, TextOverflow.fade);
    expect(find.text('查看全文'), findsOneWidget);
    expect(find.byType(AppButton), findsOneWidget);
    final button = tester.widget<AppButton>(find.byType(AppButton));
    // The action sits on the primary card: it uses the theme's solid
    // primaryForeground (white here) in dark mode.
    expect(button.backgroundColor, AppColorsExtension.light.primaryForeground);
  });

  testWidgets('view source action opens the complete source text',
      (tester) async {
    const longSource = '各位同学注意一下，期末阶段事情比较多，请大家认真看完这条通知。'
        '明天早上8:10之前请把Java作业写完，纸质版交给学习委员。'
        '本周三晚上20:00前，每个小组把课程设计选题发到班级群。';

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ReviewDraftsSourceSummary(
            isDark: false,
            title: '原始内容摘要',
            sourceText: longSource,
          ),
        ),
      ),
    );

    await tester.tap(find.text('查看全文'));
    await tester.pumpAndSettle();

    expect(find.text('原始内容'), findsOneWidget);
    expect(find.byType(SelectableText), findsOneWidget);
  });

  testWidgets('short source text does not show view source action',
      (tester) async {
    const shortSource = '明天交Java作业。';

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ReviewDraftsSourceSummary(
            isDark: false,
            title: '原始内容摘要',
            sourceText: shortSource,
          ),
        ),
      ),
    );

    expect(find.text('查看全文'), findsNothing);
    expect(find.byType(AppButton), findsNothing);
  });
}
