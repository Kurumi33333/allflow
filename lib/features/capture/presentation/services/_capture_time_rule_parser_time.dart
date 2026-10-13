part of 'capture_time_rule_parser.dart';

const _timeNumber = r'(?:\d{1,3}|[零一二两三四五六七八九十]{1,3})';

_TimeMatch? _firstTimeMatch(String text) {
  final matches = _timeMatches(text);
  return matches.isEmpty ? null : matches.first;
}

int _countTimeAnchors(String text) {
  return _timeMatches(text).length;
}

List<_TimeMatch> _timeMatches(String text) {
  final candidates = <_TimeMatch>[];

  void addCandidate(
    RegExpMatch match,
    int hour,
    int minute, {
    bool is24HourNotation = false,
    bool includeClockSuffix = false,
  }) {
    final span = _expandTimeSpanWithPeriod(
      text,
      match.start,
      match.end,
      includeClockSuffix: includeClockSuffix,
    );
    if (_isNonTemporalPoint(text, span.start, span.end) ||
        _isOpenEndedOrApproximateTime(text, span.end)) {
      return;
    }
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return;
    candidates.add(
      _TimeMatch(
        hour: hour,
        minute: minute,
        start: span.start,
        end: span.end,
        raw: span.raw,
        is24HourNotation: is24HourNotation,
      ),
    );
  }

  final cnHalf = RegExp('($_timeNumber)\\s*点半');
  for (final match in cnHalf.allMatches(text)) {
    final h = _cnDigitsToInt(match.group(1)!);
    if (h != null) {
      addCandidate(match, h, 30);
    }
  }

  final cnQuarter = RegExp('($_timeNumber)\\s*点\\s*(?:过\\s*)?(一刻|二刻|三刻)');
  for (final match in cnQuarter.allMatches(text)) {
    final h = _cnDigitsToInt(match.group(1)!);
    final minute = switch (match.group(2)) {
      '一刻' => 15,
      '二刻' => 30,
      '三刻' => 45,
      _ => null,
    };
    if (h != null && minute != null) {
      addCandidate(match, h, minute);
    }
  }

  final cnDotMinute = RegExp('($_timeNumber)\\s*点\\s*($_timeNumber)\\s*分?');
  for (final match in cnDotMinute.allMatches(text)) {
    final h = _cnDigitsToInt(match.group(1)!);
    final m = _cnDigitsToInt(match.group(2)!);
    if (h != null && m != null) {
      addCandidate(match, h, m);
    }
  }

  final cnDotOnly = RegExp('($_timeNumber)\\s*点');
  for (final match in cnDotOnly.allMatches(text)) {
    final h = _cnDigitsToInt(match.group(1)!);
    if (h != null) {
      addCandidate(match, h, 0, includeClockSuffix: true);
    }
  }

  final shiMinute = RegExp('($_timeNumber)\\s*时\\s*($_timeNumber)\\s*分');
  for (final match in shiMinute.allMatches(text)) {
    final h = _cnDigitsToInt(match.group(1)!);
    final m = _cnDigitsToInt(match.group(2)!);
    if (h != null && m != null) {
      addCandidate(match, h, m);
    }
  }

  final shiHour = RegExp('($_timeNumber)\\s*时');
  for (final match in shiHour.allMatches(text)) {
    final h = _cnDigitsToInt(match.group(1)!);
    if (h != null) {
      addCandidate(match, h, 0, includeClockSuffix: true);
    }
  }

  final hhmm = RegExp(r'(\d{1,2})\s*:\s*(\d{1,2})(?!\d)');
  for (final match in hhmm.allMatches(text)) {
    final h = int.tryParse(match.group(1)!);
    final m = int.tryParse(match.group(2)!);
    if (h != null && m != null) {
      addCandidate(match, h, m, is24HourNotation: true);
    }
  }

  candidates.sort((a, b) {
    final startCompare = a.start.compareTo(b.start);
    if (startCompare != 0) return startCompare;
    return (b.end - b.start).compareTo(a.end - a.start);
  });

  final matches = <_TimeMatch>[];
  for (final candidate in candidates) {
    final overlaps = matches.any(
      (match) => candidate.start < match.end && candidate.end > match.start,
    );
    if (!overlaps) matches.add(candidate);
  }
  return matches;
}

bool _hasInvalidTimeExpression(String text) {
  final colonTime = RegExp(r'(\d{1,2})\s*:\s*(\d{1,2})(?!\d)');
  for (final match in colonTime.allMatches(text)) {
    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null) continue;
    if (_isNonTemporalPoint(text, match.start, match.end)) continue;
    if (hour > 23 || minute > 59) return true;
    if (_hasInvalidDaypartHour(text, match.start, hour)) return true;
  }

  final pointTime = RegExp(
    '($_timeNumber)\\s*点(?:\\s*($_timeNumber)\\s*分?)?',
  );
  for (final match in pointTime.allMatches(text)) {
    final hour = _cnDigitsToInt(match.group(1)!);
    final minute = match.group(2) == null ? 0 : _cnDigitsToInt(match.group(2)!);
    if (hour == null || minute == null) continue;
    final span = _expandTimeSpanWithPeriod(text, match.start, match.end);
    if (_isNonTemporalPoint(text, span.start, span.end) ||
        _isOpenEndedOrApproximateTime(text, span.end)) {
      continue;
    }
    if (hour > 23 || minute > 59) return true;
    if (_hasInvalidDaypartHour(text, match.start, hour)) return true;
  }

  final shiTime = RegExp(
    '($_timeNumber)\\s*时(?:\\s*($_timeNumber)\\s*分)?(?:\\s*整)?',
  );
  for (final match in shiTime.allMatches(text)) {
    final hour = _cnDigitsToInt(match.group(1)!);
    final minute = match.group(2) == null ? 0 : _cnDigitsToInt(match.group(2)!);
    if (hour == null || minute == null) continue;
    if (hour > 23 || minute > 59) return true;
    if (_hasInvalidDaypartHour(text, match.start, hour)) return true;
  }
  return false;
}

bool _hasInvalidDaypartHour(String text, int start, int hour) {
  final prefix = text.substring(0, start);
  final period = RegExp(
    r'(上午|早上|早晨|清晨|一早|一大早|凌晨|午夜|半夜|中午|下午|晚上|夜里|夜间|傍晚|晚间|今晚|明晚|今夜|明夜|今早|明早|今晨|明晨)\s*$',
  ).firstMatch(prefix)?.group(1);
  if (period == null) return false;
  if (hour == 0 &&
      RegExp(r'中午|下午|晚上|夜里|夜间|傍晚|晚间|今晚|明晚|今夜|明夜').hasMatch(period)) {
    return true;
  }
  if (hour > 12 &&
      RegExp(
        r'上午|早上|早晨|清晨|一早|一大早|凌晨|午夜|半夜|中午|下午|今早|明早|今晨|明晨',
      ).hasMatch(period)) {
    return true;
  }
  return false;
}

bool _isNonTemporalPoint(String text, int start, int end) {
  final before = text.substring(0, start);
  final after = text.substring(end);
  final followsWeekdayPrefix = RegExp(r'(?:周|星期|礼拜)\s*$').hasMatch(before);
  final isWeekdayClock = followsWeekdayPrefix &&
      RegExp(r'^[一二三四五六日天]点').hasMatch(text.substring(start));
  if (followsWeekdayPrefix && !isWeekdayClock) return true;
  if (RegExp(
    r'(?:第|有|这|那|一共|总共|共有|包含|包括|列出|提出|提了)\s*$',
  ).hasMatch(before)) {
    return true;
  }
  if (RegExp(r'(?:买|加|放|来|给|拿|吃|喝|添|补)\s*$').hasMatch(before)) {
    return true;
  }
  if (RegExp(
    r'^(?:点|式|儿|水|意见|建议|要求|内容|经验|问题|事项|结论|重点|需要|需|要改|要补|改动|修改|变化|积分|分值|也不|也没|面包|盐|资料)',
  ).hasMatch(after)) {
    return true;
  }
  if (RegExp(r'\d\.$').hasMatch(before)) return true;
  return RegExp(
    r'(?:价格|股价|涨幅|指数|数值|上涨|下跌|涨了|跌了|增加|减少|下降|降低|提高|提升|上升|升高|增长了?)\s*$',
  ).hasMatch(before);
}

bool _isOpenEndedOrApproximateTime(String text, int end) {
  if (end < 0 || end > text.length) return false;
  return RegExp(
    r'^(?:多|左右|上下|前后|以后|之后|半\s*(?:多|左右|上下|前后|以后|之后)|\d{1,3}\s*分(?:多|左右|上下|前后|以后|之后))',
  ).hasMatch(text.substring(end));
}

int? _cnDigitsToInt(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;
  final asDigit = int.tryParse(s);
  if (asDigit != null) return asDigit;

  const digitMap = {
    '零': 0,
    '一': 1,
    '二': 2,
    '两': 2,
    '三': 3,
    '四': 4,
    '五': 5,
    '六': 6,
    '七': 7,
    '八': 8,
    '九': 9,
  };
  if (s == '十') return 10;
  if (s.startsWith('零') && s.length > 1) {
    return _cnDigitsToInt(s.substring(1));
  }
  if (s.contains('百')) {
    final parts = s.split('百');
    final left = parts.first;
    final right = parts.length > 1 ? parts[1] : '';
    final leftValue = left.isEmpty ? 1 : _cnDigitsToInt(left);
    final rightValue = right.isEmpty ? 0 : _cnDigitsToInt(right);
    if (leftValue == null || rightValue == null) return null;
    return leftValue * 100 + rightValue;
  }
  if (s.contains('十')) {
    final parts = s.split('十');
    final left = parts.first;
    final right = parts.length > 1 ? parts[1] : '';
    final leftValue = left.isEmpty ? 1 : digitMap[left];
    final rightValue = right.isEmpty ? 0 : digitMap[right];
    if (leftValue == null || rightValue == null) return null;
    return leftValue * 10 + rightValue;
  }
  return digitMap[s];
}

_SpanSlice _expandTimeSpanWithPeriod(
  String text,
  int start,
  int end, {
  bool includeClockSuffix = false,
}) {
  if (start < 0 || start > text.length || end > text.length || start >= end) {
    return _SpanSlice(start: start, end: end, raw: text.substring(start, end));
  }
  final prefixText = text.substring(0, start);
  final period = RegExp(
    r'(上午|早上|早晨|清晨|一早|一大早|凌晨|午夜|半夜|中午|下午|晚上|夜里|夜间|傍晚|晚间)\s*$',
  ).firstMatch(prefixText);
  final newStart = period?.start ?? start;
  var newEnd = end;
  final suffixPattern = includeClockSuffix
      ? RegExp(r'^(?:之前|以前|前(?!后)|钟|整(?!理|合|顿|改|装|修|治|编|容|体))')
      : RegExp(r'^(?:之前|以前|前(?!后))');
  final suffix = suffixPattern.firstMatch(text.substring(end));
  if (suffix != null) newEnd += suffix.end;
  return _SpanSlice(
    start: newStart,
    end: newEnd,
    raw: text.substring(newStart, newEnd),
  );
}

_SpanSlice? _daypartSpanAfterDate(String text, int dateEnd) {
  if (dateEnd < 0 || dateEnd > text.length) return null;
  final suffix = text.substring(dateEnd);
  final match = RegExp(
    r'^\s*(上午|早上|早晨|清晨|一早|一大早|凌晨|午夜|半夜|中午|下午|晚上|夜里|夜间|傍晚|晚间|今夜|明夜)',
  ).firstMatch(suffix);
  if (match == null) return null;
  return _SpanSlice(
    start: dateEnd + match.start,
    end: dateEnd + match.end,
    raw: match.group(0)!,
  );
}

String _hourContext(String dateText, String timeText) {
  if (RegExp(r'昨晚|今晚|明晚|今夜|明夜|今早|明早|今晨|明晨').hasMatch(dateText) &&
      !RegExp(
        r'上午|早上|早晨|清晨|一早|一大早|凌晨|午夜|半夜|中午|下午|晚上|夜里|夜间|傍晚|晚间|昨晚|今晚|明晚|今夜|明夜|今早|明早|今晨|明晨',
      ).hasMatch(timeText)) {
    return '$dateText$timeText';
  }
  return timeText;
}

_DaypartTime? _daypartDefaultTime(String text) {
  if (RegExp(r'凌晨|午夜|半夜').hasMatch(text)) {
    return const _DaypartTime(0, 0);
  }
  if (RegExp(r'上午|早上|早晨|清晨|一早|一大早|今早|明早|今晨|明晨').hasMatch(text)) {
    return const _DaypartTime(12, 0);
  }
  if (RegExp(r'中午').hasMatch(text)) {
    return const _DaypartTime(12, 0);
  }
  if (RegExp(r'下午').hasMatch(text)) {
    return const _DaypartTime(18, 0);
  }
  if (RegExp(r'晚上|夜里|夜间|今晚|明晚|今夜|明夜|傍晚|晚间').hasMatch(text)) {
    return const _DaypartTime(23, 59);
  }
  return null;
}
