part of 'capture_time_rule_parser.dart';

int _countDateAnchors(String text) {
  var count = 0;
  count += RegExp(r'(今天|明天|后天|大后天|今晚|明晚)').allMatches(text).length;
  count +=
      RegExp(r'(?:(?:本|这|这个|下)?(?:周|星期|礼拜))[一二三四五六日天]').allMatches(text).length;
  count += RegExp(r'\d{4}[-/.]\d{1,2}[-/.]\d{1,2}').allMatches(text).length;
  count += RegExp(r'\d{1,2}月\d{1,2}(?:日|号)?').allMatches(text).length;
  count += RegExp(r'[一二三四五六七八九十]{1,3}月[一二三四五六七八九十]{1,3}(?:日|号)?')
      .allMatches(text)
      .length;
  return count;
}

_DateMatch? _firstDateMatch(String text, DateTime now) {
  final relative = RegExp(r'(今天|明天|后天|大后天|今晚|明晚)').firstMatch(text);
  if (relative != null) {
    final token = relative.group(1)!;
    final shift = switch (token) {
      '今天' || '今晚' => 0,
      '明天' || '明晚' => 1,
      '后天' => 2,
      '大后天' => 3,
      _ => 0,
    };
    final date = DateTime(now.year, now.month, now.day + shift);
    return _DateMatch(
      date: date,
      start: relative.start,
      end: relative.end,
      raw: token,
      type: 'relative_day',
    );
  }

  final week = RegExp(
    r'((?:本|这|这个|下)?(?:周|星期|礼拜))([一二三四五六日天])',
  ).firstMatch(text);
  if (week != null) {
    final prefix = week.group(1) ?? '';
    final weekday = _weekdayFromCn(week.group(2)!);
    final nowDate = DateTime(now.year, now.month, now.day);
    final current = nowDate.weekday;
    var delta = (weekday - current + 7) % 7;
    if (prefix.startsWith('下')) {
      delta = (DateTime.daysPerWeek - current + 1) + (weekday - 1);
    }
    final date = nowDate.add(Duration(days: delta));
    return _DateMatch(
      date: date,
      start: week.start,
      end: week.end,
      raw: week.group(0)!,
      type: 'next_weekday',
    );
  }

  final fullDate =
      RegExp(r'(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})').firstMatch(text);
  if (fullDate != null) {
    final y = int.tryParse(fullDate.group(1)!);
    final m = int.tryParse(fullDate.group(2)!);
    final d = int.tryParse(fullDate.group(3)!);
    final date = _safeDate(y, m, d);
    if (date != null) {
      return _DateMatch(
        date: date,
        start: fullDate.start,
        end: fullDate.end,
        raw: fullDate.group(0)!,
        type: 'full_date',
      );
    }
  }

  final monthDay = RegExp(r'(\d{1,2})月(\d{1,2})(?:日|号)?').firstMatch(text);
  if (monthDay != null) {
    final m = int.tryParse(monthDay.group(1)!);
    final d = int.tryParse(monthDay.group(2)!);
    var year = now.year;
    var date = _safeDate(year, m, d);
    if (date != null && date.isBefore(DateTime(now.year, now.month, now.day))) {
      year += 1;
      date = _safeDate(year, m, d);
    }
    if (date != null) {
      return _DateMatch(
        date: date,
        start: monthDay.start,
        end: monthDay.end,
        raw: monthDay.group(0)!,
        type: 'month_day',
      );
    }
  }

  final cnMonthDay = RegExp(
    r'([一二三四五六七八九十]{1,3})月([一二三四五六七八九十]{1,3})(?:日|号)?',
  ).firstMatch(text);
  if (cnMonthDay != null) {
    final m = _cnDigitsToInt(cnMonthDay.group(1)!);
    final d = _cnDigitsToInt(cnMonthDay.group(2)!);
    var year = now.year;
    var date = _safeDate(year, m, d);
    if (date != null && date.isBefore(DateTime(now.year, now.month, now.day))) {
      year += 1;
      date = _safeDate(year, m, d);
    }
    if (date != null) {
      return _DateMatch(
        date: date,
        start: cnMonthDay.start,
        end: cnMonthDay.end,
        raw: cnMonthDay.group(0)!,
        type: 'month_day',
      );
    }
  }

  return null;
}

int _weekdayFromCn(String cn) {
  return switch (cn) {
    '一' => DateTime.monday,
    '二' => DateTime.tuesday,
    '三' => DateTime.wednesday,
    '四' => DateTime.thursday,
    '五' => DateTime.friday,
    '六' => DateTime.saturday,
    '日' || '天' => DateTime.sunday,
    _ => DateTime.monday,
  };
}

DateTime? _safeDate(int? y, int? m, int? d) {
  if (y == null || m == null || d == null) return null;
  if (m < 1 || m > 12) return null;
  if (d < 1 || d > 31) return null;
  final dt = DateTime(y, m, d);
  if (dt.year != y || dt.month != m || dt.day != d) return null;
  return dt;
}
