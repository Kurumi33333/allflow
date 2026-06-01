import 'package:allflow/features/calendar/presentation/widgets/calendar_heat_day_cell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('does not overflow on compact square cell', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: 30.9,
              child: CalendarHeatDayCell(
                date: DateTime(2026, 6, 1),
                localeTag: 'zh-CN',
                count: 12,
                maxCount: 20,
                isDark: false,
                isInVisibleMonth: true,
                isSelected: false,
                isToday: false,
                isExpanded: false,
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
