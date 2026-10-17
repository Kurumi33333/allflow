import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/app_date_time_picker.dart';
import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    required DateTime initial,
    DateTime? minimum,
    required void Function(DateTime?) onResult,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => onResult(
                await showAppDateTimePicker(
                  context: context,
                  initial: initial,
                  minimum: minimum,
                ),
              ),
              child: const Text('打开'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
  }

  testWidgets('done returns the wheel value', (tester) async {
    DateTime? result;
    await open(
      tester,
      initial: DateTime(2026, 10, 17, 9, 30),
      onResult: (value) => result = value,
    );

    tester
        .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
        .onDateTimeChanged(DateTime(2026, 10, 20, 18, 5));
    await tester.tap(find.byKey(const Key('app-date-time-picker-done')));
    await tester.pumpAndSettle();

    expect(result, DateTime(2026, 10, 20, 18, 5));
  });

  testWidgets('cancel returns null', (tester) async {
    DateTime? result = DateTime(2000);
    await open(
      tester,
      initial: DateTime(2026, 10, 17, 9, 30),
      onResult: (value) => result = value,
    );

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });

  testWidgets('an initial value before the minimum still opens', (
    tester,
  ) async {
    await open(
      tester,
      initial: DateTime(2020, 1, 1, 8),
      minimum: DateTime(2026, 1, 1),
      onResult: (_) {},
    );

    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
          .minimumDate,
      DateTime(2020, 1, 1, 8),
    );
  });
}
