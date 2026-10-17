import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_holiday_label.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heat_day_cell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lunar/lunar.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  test('labels 2026 statutory holidays and make-up workdays', () {
    CalendarHolidayLabel? labelFor(int month, int day) =>
        CalendarHolidayLabel.resolve(
          date: DateTime(2026, month, day),
          localeTag: 'zh-CN',
        );

    expect(labelFor(10, 1)?.text, '国庆');
    for (final day in [2, 3, 4, 5, 6, 7]) {
      expect(labelFor(10, day)?.text, '休');
      expect(
        labelFor(10, day)?.kind,
        CalendarHolidayLabelKind.restDay,
      );
    }
    expect(labelFor(10, 10)?.text, '班');
    expect(
      labelFor(10, 10)?.kind,
      CalendarHolidayLabelKind.makeUpWorkday,
    );
    expect(labelFor(9, 20)?.text, '班');
    expect(
      labelFor(9, 20)?.kind,
      CalendarHolidayLabelKind.makeUpWorkday,
    );
    expect(labelFor(9, 25)?.text, '中秋');
    expect(labelFor(10, 31)?.text, '万圣节');
  });

  testWidgets('out-of-month dates use readable secondary colors in both themes',
      (tester) async {
    await tester.pumpWidget(_calendarCellApp(AppTheme.light, isDark: false));
    expect(
      tester.widget<Text>(find.text('31')).style?.color,
      AppColors.textTertiary,
    );

    await tester.pumpWidget(_calendarCellApp(AppTheme.dark, isDark: true));
    // MaterialApp animates theme changes; let the light->dark lerp finish.
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('31')).style?.color,
      AppColors.darkTextTertiary,
    );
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

  testWidgets('uses a dot indicator instead of rendering task count text',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: AppSpacing.xl2,
              child: CalendarHeatDayCell(
                date: DateTime(2026, 6, 2),
                localeTag: 'en-US',
                count: 4,
                maxCount: 4,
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

    expect(find.text('2'), findsOneWidget);
    expect(find.text('4'), findsNothing);
    expect(find.byKey(CalendarHeatDayCell.taskIndicatorDotKey), findsOneWidget);
  });

  testWidgets('renders circular day cells with centered date text',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: AppSpacing.xl2,
              child: CalendarHeatDayCell(
                date: DateTime(2026, 6, 2),
                localeTag: 'en-US',
                count: 0,
                maxCount: 4,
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

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(CalendarHeatDayCell),
        matching: find.byType(Material),
      ),
    );
    final cellRect = tester.getRect(find.byType(CalendarHeatDayCell));
    final dayRect = tester.getRect(find.text('2'));

    expect(material.shape, isA<CircleBorder>());
    expect(dayRect.center.dx, moreOrLessEquals(cellRect.center.dx));
    expect(dayRect.center.dy, moreOrLessEquals(cellRect.center.dy));
  });

  testWidgets('shows lunar date beneath ordinary Chinese calendar dates',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: AppSpacing.xl2,
              child: CalendarHeatDayCell(
                date: DateTime(2026, 10, 13),
                localeTag: 'zh-CN',
                count: 0,
                maxCount: 4,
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

    final lunarDate = Lunar.fromDate(DateTime(2026, 10, 13));
    final label = lunarDate.getDayInChinese() == '初一'
        ? '${lunarDate.getMonthInChinese()}月'
        : lunarDate.getDayInChinese();
    final dayRect = tester.getRect(find.text('13'));
    final lunarLabel = tester.widget<Text>(find.text(label));

    expect(lunarLabel.style?.color, AppColors.textTertiary);
    expect(
      tester.getRect(find.text(label)).center.dy,
      greaterThan(dayRect.center.dy),
    );
  });

  testWidgets('uses the selected surface color for lunar dates',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: AppSpacing.xl2,
              child: CalendarHeatDayCell(
                date: DateTime(2026, 10, 13),
                localeTag: 'zh-CN',
                count: 0,
                maxCount: 4,
                isDark: false,
                isInVisibleMonth: true,
                isSelected: true,
                isToday: false,
                isExpanded: false,
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );

    final lunarDate = Lunar.fromDate(DateTime(2026, 10, 13));
    final label = lunarDate.getDayInChinese() == '初一'
        ? '${lunarDate.getMonthInChinese()}月'
        : lunarDate.getDayInChinese();
    expect(tester.widget<Text>(find.text(label)).style?.color,
        AppColors.surfaceOverlay);
  });

  testWidgets('shows the lunar month on the first lunar day', (tester) async {
    final date = DateTime(2026, 10, 1);
    final firstLunarDay = List<DateTime>.generate(
      32,
      (offset) => date.add(Duration(days: offset)),
    ).firstWhere(
        (candidate) => Lunar.fromDate(candidate).getDayInChinese() == '初一');
    final lunarDate = Lunar.fromDate(firstLunarDay);
    final monthLabel = '${lunarDate.getMonthInChinese()}月';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: AppSpacing.xl2,
              child: CalendarHeatDayCell(
                date: firstLunarDay,
                localeTag: 'zh-CN',
                count: 0,
                maxCount: 4,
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

    expect(find.text(monthLabel), findsOneWidget);
  });

  testWidgets('shows localized holiday below unselected dates', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: AppSpacing.xl2,
              child: CalendarHeatDayCell(
                date: DateTime(2026, 10, 1),
                localeTag: 'zh-CN',
                count: 0,
                maxCount: 4,
                isDark: false,
                isInVisibleMonth: true,
                isSelected: false,
                isToday: false,
                isExpanded: false,
                holidayLabel: CalendarHolidayLabel.resolve(
                  date: DateTime(2026, 10, 1),
                  localeTag: 'zh-CN',
                ),
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );

    final dayRect = tester.getRect(find.text('1'));
    final holiday = tester.widget<Text>(find.text('国庆'));
    final holidayRect = tester.getRect(find.text('国庆'));

    expect(holiday.style?.color, AppColors.holidayText);
    expect(holidayRect.center.dy, greaterThan(dayRect.center.dy));
  });

  testWidgets('keeps holiday label visible for selected dates', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: AppSpacing.xl2,
              child: CalendarHeatDayCell(
                date: DateTime(2026, 10, 1),
                localeTag: 'zh-CN',
                count: 0,
                maxCount: 4,
                isDark: false,
                isInVisibleMonth: true,
                isSelected: true,
                isToday: false,
                isExpanded: false,
                holidayLabel: const CalendarHolidayLabel(
                  '国庆',
                  CalendarHolidayLabelKind.festival,
                ),
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('1'), findsOneWidget);
    expect(find.text('国庆'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('国庆')).style?.color,
      AppColors.surfaceOverlay,
    );
  });

  testWidgets('hides task dot when the date has no tasks', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: AppSpacing.xl2,
              child: CalendarHeatDayCell(
                date: DateTime(2026, 6, 2),
                localeTag: 'zh-CN',
                count: 0,
                maxCount: 4,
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

    expect(find.byKey(CalendarHeatDayCell.taskIndicatorDotKey), findsNothing);
  });
}

Widget _calendarCellApp(ThemeData theme, {required bool isDark}) {
  return MaterialApp(
    theme: theme,
    home: Scaffold(
      body: Center(
        child: SizedBox.square(
          dimension: 48,
          child: CalendarHeatDayCell(
            date: DateTime(2026, 5, 31),
            localeTag: 'zh-CN',
            count: 0,
            maxCount: 0,
            isDark: isDark,
            isInVisibleMonth: false,
            isSelected: false,
            isToday: false,
            isExpanded: false,
            onTap: () {},
          ),
        ),
      ),
    ),
  );
}
