import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  group('formatTaskSubtitle', () {
    final now = DateTime(2026, 6, 9, 10);

    test('uses relative labels through three days out', () {
      expect(
        formatTaskSubtitle(DateTime(2026, 6, 9, 18), now: now),
        '今天 下午6:00',
      );
      expect(
        formatTaskSubtitle(DateTime(2026, 6, 10, 18), now: now),
        '明天 下午6:00',
      );
      expect(
        formatTaskSubtitle(DateTime(2026, 6, 11, 18), now: now),
        '后天 下午6:00',
      );
      expect(
        formatTaskSubtitle(DateTime(2026, 6, 12, 18), now: now),
        '三天后 下午6:00',
      );
    });

    test('uses date for more than three days out', () {
      expect(
        formatTaskSubtitle(DateTime(2026, 6, 13, 18), now: now),
        '6月13日 下午6:00',
      );
    });
  });

  group('formatSharedDue', () {
    final now = DateTime(2026, 6, 9, 10);

    test('uses relative labels through three days out', () {
      expect(formatSharedDue(DateTime(2026, 6, 9, 18), now: now), '今天 下午6:00');
      expect(formatSharedDue(DateTime(2026, 6, 10, 18), now: now), '明天 下午6:00');
      expect(formatSharedDue(DateTime(2026, 6, 11, 18), now: now), '后天 下午6:00');
      expect(
        formatSharedDue(DateTime(2026, 6, 12, 18), now: now),
        '三天后 下午6:00',
      );
    });

    test('uses date for more than three days out', () {
      expect(
        formatSharedDue(DateTime(2026, 6, 13, 18), now: now),
        '6月13日 下午6:00',
      );
    });
  });

  group('formatPeriodTime', () {
    test('returns period-aware time label', () {
      expect(formatPeriodTime(DateTime(2026, 6, 9, 9, 5)), '上午9:05');
      expect(formatPeriodTime(DateTime(2026, 6, 9, 18)), '下午6:00');
    });
  });
}
