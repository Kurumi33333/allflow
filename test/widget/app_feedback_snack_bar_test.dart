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
    expect(
      snackBar.duration,
      AppMotion.feedbackSnackBarDuration + AppMotion.noticeExitLead,
    );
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

  testWidgets('action feedback expires after its duration in normal navigation',
      (tester) async {
    const duration = Duration(seconds: 5);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAppFeedbackSnackBar(
                context,
                '已安排1项任务',
                duration: duration,
                action: SnackBarAction(label: '撤销', onPressed: () {}),
              ),
              child: const Text('show'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('show'));
    await tester.pump();

    final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.persist, isFalse);
    await tester.pumpAndSettle();
    await tester.pump(duration);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('action feedback remains available for accessible navigation',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(accessibleNavigation: true),
          child: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showAppFeedbackSnackBar(
                  context,
                  '已安排1项任务',
                  duration: const Duration(seconds: 5),
                  action: SnackBarAction(label: '撤销', onPressed: () {}),
                ),
                child: const Text('show'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('show'));
    await tester.pump();

    expect(tester.widget<SnackBar>(find.byType(SnackBar)).persist, isTrue);
  });

  testWidgets('action runs inside the capsule and dismisses the feedback',
      (tester) async {
    var undone = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAppFeedbackSnackBar(
                context,
                '已完成',
                action: SnackBarAction(label: '撤销', onPressed: () => undone++),
              ),
              child: const Text('show'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBarAction), findsNothing);

    await tester.tap(find.text('撤销'));
    await tester.pumpAndSettle();

    expect(undone, 1);
    expect(find.text('已完成'), findsNothing);
  });
}
