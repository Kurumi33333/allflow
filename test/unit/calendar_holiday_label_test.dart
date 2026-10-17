import 'package:allflow/features/calendar/presentation/widgets/calendar_holiday_label.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CalendarHolidayLabel? zh(int y, int m, int d) =>
      CalendarHolidayLabel.resolve(date: DateTime(y, m, d), localeTag: 'zh-CN');

  test('resolves Chinese holidays, rest days and make-up workdays', () {
    expect(zh(2026, 10, 1)?.kind, CalendarHolidayLabelKind.festival);
    expect(zh(2026, 10, 3)?.text, '休');
    expect(zh(2026, 10, 10)?.text, '班');
    expect(zh(2026, 10, 14), isNull);
  });

  test('repeated lookups return the memoized label', () {
    final first = zh(2026, 10, 3);
    expect(identical(zh(2026, 10, 3), first), isTrue);
    // The locale is part of the key.
    expect(
      CalendarHolidayLabel.resolve(
        date: DateTime(2026, 10, 3),
        localeTag: 'en-US',
      ),
      isNull,
    );
  });
}
