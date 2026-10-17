import 'package:allflow/shared/widgets/app_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpApp(
    WidgetTester tester,
    void Function(String?) onResult,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => onResult(
              await showAppDialog<String>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('确认吗'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop('ok'),
                      child: const Text('好'),
                    ),
                  ],
                ),
              ),
            ),
            child: const Text('打开'),
          ),
        ),
      ),
    );
  }

  double dialogScale(WidgetTester tester) => tester
      .widget<Transform>(
        find
            .ancestor(
              of: find.byType(AlertDialog),
              matching: find.byType(Transform),
            )
            .first,
      )
      .transform
      .getMaxScaleOnAxis();

  testWidgets('enters from slightly larger and settles at full size',
      (tester) async {
    await pumpApp(tester, (_) {});
    await tester.tap(find.text('打开'));
    await tester.pump(const Duration(milliseconds: 30));
    final entering = dialogScale(tester);
    await tester.pumpAndSettle();

    expect(find.text('确认吗'), findsOneWidget);
    expect(entering, greaterThan(1.0));
    expect(dialogScale(tester), closeTo(1.0, 0.001));
  });

  testWidgets('returns the chosen value after closing', (tester) async {
    String? result;
    await pumpApp(tester, (value) => result = value);
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('好'));
    await tester.pumpAndSettle();

    expect(result, 'ok');
    expect(find.text('确认吗'), findsNothing);
  });

  testWidgets('tapping the barrier dismisses with null', (tester) async {
    String? result = 'untouched';
    await pumpApp(tester, (value) => result = value);
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(result, isNull);
    expect(find.text('确认吗'), findsNothing);
  });
}
