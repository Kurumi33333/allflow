import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  group('formatTaskListTime', () {
    final now = DateTime(2026, 6, 9, 10);

    test('uses immediate and minute labels for near deadlines', () {
      expect(formatTaskListTime(now, now: now), '现在');
      expect(
        formatTaskListTime(now.add(const Duration(seconds: 59)), now: now),
        '现在',
      );
      expect(
        formatTaskListTime(now.add(const Duration(minutes: 1)), now: now),
        '1分钟后',
      );
      expect(
        formatTaskListTime(now.add(const Duration(minutes: 3)), now: now),
        '3分钟后',
      );
      expect(
        formatTaskListTime(now.add(const Duration(minutes: 59)), now: now),
        '59分钟后',
      );
    });

    test('uses overdue labels for recent missed deadlines', () {
      expect(
        formatTaskListTime(now.subtract(const Duration(seconds: 30)), now: now),
        '刚刚过期',
      );
      expect(
        formatTaskListTime(now.subtract(const Duration(minutes: 3)), now: now),
        '3分钟前',
      );
      expect(
        formatTaskListTime(now.subtract(const Duration(hours: 2)), now: now),
        '2小时前',
      );
      expect(
        formatTaskListTime(now.subtract(const Duration(days: 2)), now: now),
        '2天前',
      );
    });

    test('uses day and weekday labels for upcoming deadlines', () {
      expect(
        formatTaskListTime(DateTime(2026, 6, 9, 18), now: now),
        '今天 下午6:00',
      );
      expect(
        formatTaskListTime(DateTime(2026, 6, 10, 9), now: now),
        '明天 上午9:00',
      );
      expect(
        formatTaskListTime(DateTime(2026, 6, 11, 14), now: now),
        '后天 下午2:00',
      );
      expect(
        formatTaskListTime(DateTime(2026, 6, 12, 16), now: now),
        '周五 下午4:00',
      );
    });

    test('uses date for distant and cross-year deadlines', () {
      expect(
        formatTaskListTime(DateTime(2026, 6, 18, 16), now: now),
        '6月18日 下午4:00',
      );
      expect(
        formatTaskListTime(DateTime(2027, 1, 3, 9), now: now),
        '2027年1月3日 上午9:00',
      );
    });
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
      expect(formatPeriodTime(DateTime(2026, 6, 9, 0)), '上午0:00');
      expect(formatPeriodTime(DateTime(2026, 6, 9, 9, 5)), '上午9:05');
      expect(formatPeriodTime(DateTime(2026, 6, 9, 12)), '下午12:00');
      expect(formatPeriodTime(DateTime(2026, 6, 9, 18)), '下午6:00');
    });
  });
}
