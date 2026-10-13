part of 'capture_time_rule_parser.dart';

final _relativeDatePattern = RegExp(
  r'(大后天|后天|前天|大前天|明天|明日|明儿|明早|明晨|明晚|明夜|昨天|昨日|昨儿|昨晚|今天|今日|今儿|今早|今晨|今晚|今夜)',
);

final _weekDatePattern = RegExp(
  r'((?:本|这|这个|下下|下|上)?(?:周|星期|礼拜))([一二三四五六日天])',
);

final _yearMonthDayPattern = RegExp(
  r'((?:今年|明年|后年|(?:19|20)\d{2}年)\s*)?((?:\d{1,2}|[零一二两三四五六七八九十]{1,3}))\s*月\s*((?:\d{1,2}|[零一二两三四五六七八九十]{1,3}))(?:日|号)?',
);

final _nextMonthDayPattern = RegExp(
  r'(?<!下)下(?:个)?月\s*((?:\d{1,2}|[零一二两三四五六七八九十]{1,3}))(?:日|号)?',
);

final _nextNextMonthDayPattern = RegExp(
  r'下下(?:个)?月\s*((?:\d{1,2}|[零一二两三四五六七八九十]{1,3}))(?:日|号)?',
);

final _nextMonthStartPattern = RegExp(r'(?<!下)下(?:个)?月初');

final _nextNextMonthStartPattern = RegExp(r'下下(?:个)?月初');

final _yearStartPattern = RegExp(r'((?:今年|明年|后年)\s*)初');

final _numericMonthEndPattern = RegExp(
  r'(?<!\d)((?:\d{1,2}|[零一二两三四五六七八九十]{1,3}))月(?:底|末)',
);

final _dayOfMonthPattern = RegExp(
  r'(?<![\d月])((?:\d{1,2}|[零一二两三四五六七八九十]{1,3}))(?:日|号)',
);

final _weekendPattern = RegExp(
  r'(下(?:个)?(?:周末|星期末|礼拜末)|(?:本|这|这个)(?:周末|星期末|礼拜末)|周末|星期末|礼拜末)',
);

final _numericShortDatePattern =
    RegExp(r'(?<!\d)(\d{1,2})[/.-](\d{1,2})(?!\d)');

int _countDateAnchors(String text) {
  final patterns = <RegExp>[
    _relativeDatePattern,
    _weekDatePattern,
    RegExp(r'\d{4}[-/.]\d{1,2}[-/.]\d{1,2}'),
    _yearMonthDayPattern,
    _nextMonthDayPattern,
    _nextNextMonthDayPattern,
    _dayOfMonthPattern,
    _weekendPattern,
    _nextMonthStartPattern,
    _nextNextMonthStartPattern,
    _yearStartPattern,
    _numericMonthEndPattern,
    RegExp(r'(?:下(?:个)?月)?(?:底|月底|月末)'),
    RegExp(r'(?:(?:今年|明年|后年)\s*)?年底'),
    _numericShortDatePattern,
  ];
  final spans = <({int start, int end})>[];
  for (final pattern in patterns) {
    for (final match in pattern.allMatches(text)) {
      if (pattern == _dayOfMonthPattern &&
          _isNonTemporalDayOfMonth(text, match.start, match.end)) {
        continue;
      }
      if (pattern == _numericShortDatePattern &&
          !_isNumericShortDateCandidate(match)) {
        continue;
      }
      spans.add((start: match.start, end: match.end));
    }
  }
  spans.sort((a, b) {
    final startOrder = a.start.compareTo(b.start);
    return startOrder != 0 ? startOrder : b.end.compareTo(a.end);
  });
  var count = 0;
  var end = -1;
  for (final span in spans) {
    if (span.start >= end) {
      count++;
      end = span.end;
    }
  }
  return count;
}

bool _hasInvalidDateExpression(String text, DateTime now) {
  final fullDate = RegExp(r'(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})');
  for (final match in fullDate.allMatches(text)) {
    if (_safeDate(
          int.tryParse(match.group(1)!),
          int.tryParse(match.group(2)!),
          int.tryParse(match.group(3)!),
        ) ==
        null) {
      return true;
    }
  }

  for (final match in _yearMonthDayPattern.allMatches(text)) {
    final month = _cnDigitsToInt(match.group(2)!);
    final day = _cnDigitsToInt(match.group(3)!);
    final qualifier = match.group(1);
    if (qualifier == null) {
      if (!_isValidRecurringMonthDay(month, day)) return true;
    } else if (_safeDate(_yearFromQualifier(qualifier, now), month, day) ==
        null) {
      return true;
    }
  }

  for (final match in _nextMonthDayPattern.allMatches(text)) {
    final day = _cnDigitsToInt(match.group(1)!);
    final nextMonth = DateTime(now.year, now.month + 1);
    if (_safeDate(nextMonth.year, nextMonth.month, day) == null) return true;
  }

  for (final match in _nextNextMonthDayPattern.allMatches(text)) {
    final day = _cnDigitsToInt(match.group(1)!);
    final monthAfterNext = DateTime(now.year, now.month + 2);
    if (_safeDate(monthAfterNext.year, monthAfterNext.month, day) == null) {
      return true;
    }
  }

  for (final match in _numericMonthEndPattern.allMatches(text)) {
    final month = _cnDigitsToInt(match.group(1)!);
    if (month == null || month < 1 || month > 12) return true;
  }

  for (final match in _dayOfMonthPattern.allMatches(text)) {
    if (_isNonTemporalDayOfMonth(text, match.start, match.end)) continue;
    final day = _cnDigitsToInt(match.group(1)!);
    if (day == null || day < 1 || day > 31) return true;
  }

  for (final match in _numericShortDatePattern.allMatches(text)) {
    if (!_isNumericShortDateCandidate(match)) continue;
    if (!_isValidRecurringMonthDay(
      int.tryParse(match.group(1)!),
      int.tryParse(match.group(2)!),
    )) {
      return true;
    }
  }
  return false;
}

_DateMatch? _firstDateMatch(String text, DateTime now) {
  final relative = _relativeDatePattern.firstMatch(text);
  if (relative != null) {
    final token = relative.group(1)!;
    final shift = switch (token) {
      '大后天' => 3,
      '后天' => 2,
      '前天' => -2,
      '大前天' => -3,
      '明天' || '明日' || '明儿' || '明早' || '明晨' || '明晚' => 1,
      '明夜' => 1,
      '昨天' || '昨日' || '昨儿' || '昨晚' => -1,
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

  final week = _weekDatePattern.firstMatch(text);
  if (week != null) {
    final prefix = week.group(1)!;
    final weekday = _weekdayFromCn(week.group(2)!);
    final nowDate = DateTime(now.year, now.month, now.day);
    final weekStart = nowDate.subtract(Duration(days: nowDate.weekday - 1));
    final weekdayOffset = weekday - DateTime.monday;
    final date = prefix.startsWith('下下')
        ? weekStart
            .add(Duration(days: 2 * DateTime.daysPerWeek + weekdayOffset))
        : prefix.startsWith('下')
            ? weekStart
                .add(Duration(days: DateTime.daysPerWeek + weekdayOffset))
            : prefix.startsWith('上')
                ? weekStart.subtract(
                    Duration(days: DateTime.daysPerWeek - weekdayOffset))
                : prefix.startsWith('本') || prefix.startsWith('这')
                    ? weekStart.add(Duration(days: weekdayOffset))
                    : nowDate.add(
                        Duration(days: (weekday - nowDate.weekday + 7) % 7));
    return _DateMatch(
      date: date,
      start: week.start,
      end: week.end,
      raw: week.group(0)!,
      type: 'weekday',
    );
  }

  final weekend = _weekendPattern.firstMatch(text);
  if (weekend != null) {
    final token = weekend.group(1)!;
    final nowDate = DateTime(now.year, now.month, now.day);
    final weekStart = nowDate.subtract(Duration(days: nowDate.weekday - 1));
    final weekShift = token.startsWith('下') ? DateTime.daysPerWeek : 0;
    final date = weekStart.add(Duration(days: weekShift + 6));
    return _DateMatch(
      date: date,
      start: weekend.start,
      end: weekend.end,
      raw: token,
      type: 'weekend',
    );
  }

  final fullDate =
      RegExp(r'(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})').firstMatch(text);
  if (fullDate != null) {
    final date = _safeDate(
      int.tryParse(fullDate.group(1)!),
      int.tryParse(fullDate.group(2)!),
      int.tryParse(fullDate.group(3)!),
    );
    if (date != null) {
      var end = fullDate.end;
      if (end < text.length && RegExp(r'^[Tt]').hasMatch(text.substring(end))) {
        end++;
      }
      return _DateMatch(
        date: date,
        start: fullDate.start,
        end: end,
        raw: text.substring(fullDate.start, end),
        type: 'full_date',
      );
    }
  }

  final yearMonthDay = _yearMonthDayPattern.firstMatch(text);
  if (yearMonthDay != null) {
    final qualifier = yearMonthDay.group(1);
    final year = _yearFromQualifier(qualifier, now);
    final month = _cnDigitsToInt(yearMonthDay.group(2)!);
    final day = _cnDigitsToInt(yearMonthDay.group(3)!);
    final date = qualifier == null
        ? _resolveMonthDay(now, month, day)
        : _safeDate(year, month, day);
    if (date != null) {
      return _DateMatch(
        date: date,
        start: yearMonthDay.start,
        end: yearMonthDay.end,
        raw: yearMonthDay.group(0)!,
        type: 'month_day',
      );
    }
  }

  final nextNextMonthDay = _nextNextMonthDayPattern.firstMatch(text);
  if (nextNextMonthDay != null) {
    final monthStart = DateTime(now.year, now.month + 2);
    final day = _cnDigitsToInt(nextNextMonthDay.group(1)!);
    final date = _safeDate(monthStart.year, monthStart.month, day);
    if (date != null) {
      return _DateMatch(
        date: date,
        start: nextNextMonthDay.start,
        end: nextNextMonthDay.end,
        raw: nextNextMonthDay.group(0)!,
        type: 'next_month_day',
      );
    }
  }

  final nextMonthDay = _nextMonthDayPattern.firstMatch(text);
  if (nextMonthDay != null) {
    final monthStart = DateTime(now.year, now.month + 1);
    final day = _cnDigitsToInt(nextMonthDay.group(1)!);
    final date = _safeDate(monthStart.year, monthStart.month, day);
    if (date != null) {
      return _DateMatch(
        date: date,
        start: nextMonthDay.start,
        end: nextMonthDay.end,
        raw: nextMonthDay.group(0)!,
        type: 'next_month_day',
      );
    }
  }

  final nextNextMonthStart = _nextNextMonthStartPattern.firstMatch(text);
  if (nextNextMonthStart != null) {
    final monthStart = DateTime(now.year, now.month + 2);
    return _DateMatch(
      date: DateTime(monthStart.year, monthStart.month, 1),
      start: nextNextMonthStart.start,
      end: nextNextMonthStart.end,
      raw: nextNextMonthStart.group(0)!,
      type: 'month_start',
    );
  }

  final nextMonthStart = _nextMonthStartPattern.firstMatch(text);
  if (nextMonthStart != null) {
    final monthStart = DateTime(now.year, now.month + 1);
    return _DateMatch(
      date: DateTime(monthStart.year, monthStart.month, 1),
      start: nextMonthStart.start,
      end: nextMonthStart.end,
      raw: nextMonthStart.group(0)!,
      type: 'month_start',
    );
  }

  final yearStart = _yearStartPattern.firstMatch(text);
  if (yearStart != null) {
    final year = _yearFromQualifier(yearStart.group(1), now);
    return _DateMatch(
      date: DateTime(year, 1, 1),
      start: yearStart.start,
      end: yearStart.end,
      raw: yearStart.group(0)!,
      type: 'year_start',
    );
  }

  final monthDay = RegExp(r'(\d{1,2})月(\d{1,2})(?:日|号)?').firstMatch(text);
  if (monthDay != null) {
    final date = _resolveMonthDay(
      now,
      int.tryParse(monthDay.group(1)!),
      int.tryParse(monthDay.group(2)!),
    );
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
    final date = _resolveMonthDay(
      now,
      _cnDigitsToInt(cnMonthDay.group(1)!),
      _cnDigitsToInt(cnMonthDay.group(2)!),
    );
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

  final dayOfMonth = _dayOfMonthPattern.firstMatch(text);
  if (dayOfMonth != null &&
      !_isNonTemporalDayOfMonth(text, dayOfMonth.start, dayOfMonth.end)) {
    final date = _resolveDayOfMonth(
      now,
      _cnDigitsToInt(dayOfMonth.group(1)!),
    );
    if (date != null) {
      return _DateMatch(
        date: date,
        start: dayOfMonth.start,
        end: dayOfMonth.end,
        raw: dayOfMonth.group(0)!,
        type: 'day_of_month',
      );
    }
  }

  final shortDate = _numericShortDatePattern.firstMatch(text);
  if (shortDate != null && _isNumericShortDateCandidate(shortDate)) {
    final date = _resolveMonthDay(
      now,
      int.tryParse(shortDate.group(1)!),
      int.tryParse(shortDate.group(2)!),
    );
    if (date != null) {
      return _DateMatch(
        date: date,
        start: shortDate.start,
        end: shortDate.end,
        raw: shortDate.group(0)!,
        type: 'month_day',
      );
    }
  }

  final nextNextMonthEnd = RegExp(r'下下(?:个)?月(?:底|末)').firstMatch(text);
  if (nextNextMonthEnd != null) {
    final monthStart = DateTime(now.year, now.month + 2);
    final date = DateTime(monthStart.year, monthStart.month + 1, 0);
    return _DateMatch(
      date: date,
      start: nextNextMonthEnd.start,
      end: nextNextMonthEnd.end,
      raw: nextNextMonthEnd.group(0)!,
      type: 'month_end',
    );
  }

  final nextMonthEnd = RegExp(r'(?<!下)下(?:个)?月(?:底|末)').firstMatch(text);
  if (nextMonthEnd != null) {
    final nextMonth = DateTime(now.year, now.month + 1);
    final date = DateTime(nextMonth.year, nextMonth.month + 1, 0);
    return _DateMatch(
      date: date,
      start: nextMonthEnd.start,
      end: nextMonthEnd.end,
      raw: nextMonthEnd.group(0)!,
      type: 'month_end',
    );
  }

  final numericMonthEnd = _numericMonthEndPattern.firstMatch(text);
  if (numericMonthEnd != null) {
    final month = _cnDigitsToInt(numericMonthEnd.group(1)!);
    final date = _resolveMonthEnd(now, month);
    if (date != null) {
      return _DateMatch(
        date: date,
        start: numericMonthEnd.start,
        end: numericMonthEnd.end,
        raw: numericMonthEnd.group(0)!,
        type: 'month_end',
      );
    }
  }

  final monthEnd = RegExp(r'(?:(?:本|这|这个)月)?(?:月底|月末)').firstMatch(text);
  if (monthEnd != null) {
    final date = DateTime(now.year, now.month + 1, 0);
    return _DateMatch(
      date: date,
      start: monthEnd.start,
      end: monthEnd.end,
      raw: monthEnd.group(0)!,
      type: 'month_end',
    );
  }

  final yearEnd = RegExp(r'(?:(今年|明年|后年)\s*)?年底').firstMatch(text);
  if (yearEnd != null) {
    final year = _yearFromQualifier(yearEnd.group(1), now);
    final date = DateTime(year, 12, 31);
    return _DateMatch(
      date: date,
      start: yearEnd.start,
      end: yearEnd.end,
      raw: yearEnd.group(0)!,
      type: 'year_end',
    );
  }

  return null;
}

DateTime? _resolveMonthDay(DateTime now, int? month, int? day) {
  final referenceDate = DateTime(now.year, now.month, now.day);
  for (var year = now.year; year <= now.year + 8; year++) {
    final date = _safeDate(year, month, day);
    if (date != null && !date.isBefore(referenceDate)) return date;
  }
  return null;
}

DateTime? _resolveMonthEnd(DateTime now, int? month) {
  if (month == null || month < 1 || month > 12) return null;
  final referenceDate = DateTime(now.year, now.month, now.day);
  for (var year = now.year; year <= now.year + 8; year++) {
    final date = DateTime(year, month + 1, 0);
    if (!date.isBefore(referenceDate)) return date;
  }
  return null;
}

DateTime? _resolveDayOfMonth(DateTime now, int? day) {
  if (day == null || day < 1 || day > 31) return null;
  for (var monthOffset = 0; monthOffset <= 12; monthOffset++) {
    final monthStart = DateTime(now.year, now.month + monthOffset);
    final date = _safeDate(monthStart.year, monthStart.month, day);
    if (date != null &&
        !date.isBefore(DateTime(now.year, now.month, now.day))) {
      return date;
    }
  }
  return null;
}

bool _isNonTemporalDayOfMonth(String text, int start, int end) {
  final before = text.substring(0, start);
  final after = text.substring(end);
  if (RegExp(r'(?:第|编号(?:为)?)\s*$').hasMatch(before)) return true;
  return RegExp(r'^\s*(?:桌|线|号楼|栋|楼|座|房间|会议室|窗口|文件|版本|订单|产品|门牌)')
      .hasMatch(after);
}

bool _isNumericShortDateCandidate(RegExpMatch match) {
  final month = match.group(1)!;
  final day = match.group(2)!;
  if (month.length == 1 && day.length == 1) return false;
  if (match.group(0)!.contains('.') && month.length == 1) return false;
  return true;
}

bool _isValidRecurringMonthDay(int? month, int? day) {
  for (var year = 2000; year <= 2400; year++) {
    if (_safeDate(year, month, day) != null) return true;
  }
  return false;
}

_DateMatch? _withBeforeQualifier(String text, _DateMatch? match) {
  if (match == null || match.end >= text.length) return match;
  final qualifier = RegExp(r'^(?:之前|前)').firstMatch(text.substring(match.end));
  if (qualifier == null) return match;
  final end = match.end + qualifier.end;
  return _DateMatch(
    date: match.date,
    start: match.start,
    end: end,
    raw: text.substring(match.start, end),
    type: match.type,
  );
}

int _yearFromQualifier(String? qualifier, DateTime now) {
  final value = qualifier?.trim();
  if (value == null || value.isEmpty) return now.year;
  if (value == '明年') return now.year + 1;
  if (value == '后年') return now.year + 2;
  if (value == '今年') return now.year;
  return int.tryParse(value.replaceFirst('年', '')) ?? now.year;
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
