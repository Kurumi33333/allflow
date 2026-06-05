import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';

void main() {
  testWidgets('app feedback snack bar uses motor and two second duration',
      (tester) async {
    final messengerKey = GlobalKey<ScaffoldMessengerState>();

    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: messengerKey,
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () => showAppFeedbackSnackBar(context, '无法读取图片，请重试'),
                child: const Text('show'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('show'));
    await tester.pump();

    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.duration, AppMotion.feedbackSnackBarDuration);
    expect(find.byType(SingleMotionBuilder), findsOneWidget);
    expect(find.text('无法读取图片，请重试'), findsOneWidget);
  });

  testWidgets('app feedback snack bar replaces current message without queue',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => showAppFeedbackSnackBar(context, '第一条'),
                    child: const Text('one'),
                  ),
                  TextButton(
                    onPressed: () => showAppFeedbackSnackBar(context, '第二条'),
                    child: const Text('two'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('one'));
    await tester.pump();
    await tester.tap(find.text('two'));
    await tester.pump();

    expect(find.text('第一条'), findsNothing);
    expect(find.text('第二条'), findsOneWidget);
  });
}
