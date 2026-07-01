part of 'capture_time_rule_parser.dart';

_TimeMatch? _firstTimeMatch(String text) {
  final matches = _timeMatches(text);
  return matches.isEmpty ? null : matches.first;
}

int _countTimeAnchors(String text) {
  return _timeMatches(text).length;
}

List<_TimeMatch> _timeMatches(String text) {
  final candidates = <_TimeMatch>[];

  void addCandidate(RegExpMatch match, int hour, int minute) {
    final span = _expandTimeSpanWithPeriod(text, match.start, match.end);
    candidates.add(
      _TimeMatch(
        hour: hour.clamp(0, 23),
        minute: minute.clamp(0, 59),
        start: span.start,
        end: span.end,
        raw: span.raw,
      ),
    );
  }

  final cnHalf = RegExp(r'([零一二两三四五六七八九十\d]{1,3})\s*点半');
  for (final match in cnHalf.allMatches(text)) {
    final h = _cnDigitsToInt(match.group(1)!);
    if (h != null) {
      addCandidate(match, h, 30);
    }
  }

  final cnDotMinute = RegExp(
    r'([零一二两三四五六七八九十\d]{1,3})\s*点\s*([零一二两三四五六七八九十\d]{1,2})\s*分?',
  );
  for (final match in cnDotMinute.allMatches(text)) {
    final h = _cnDigitsToInt(match.group(1)!);
    final m = _cnDigitsToInt(match.group(2)!);
    if (h != null && m != null) {
      addCandidate(match, h, m);
    }
  }

  final cnDotOnly = RegExp(r'([零一二两三四五六七八九十\d]{1,3})\s*点');
  for (final match in cnDotOnly.allMatches(text)) {
    final h = _cnDigitsToInt(match.group(1)!);
    if (h != null) {
      addCandidate(match, h, 0);
    }
  }

  final hhmm = RegExp(r'(\d{1,2})\s*:\s*(\d{2})');
  for (final match in hhmm.allMatches(text)) {
    final h = int.tryParse(match.group(1)!);
    final m = int.tryParse(match.group(2)!);
    if (h != null && m != null) {
      addCandidate(match, h, m);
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

_SpanSlice _expandTimeSpanWithPeriod(String text, int start, int end) {
  if (start <= 0 || start > text.length || end > text.length || start >= end) {
    return _SpanSlice(start: start, end: end, raw: text.substring(start, end));
  }
  final prefixText = text.substring(0, start);
  final period =
      RegExp(r'(上午|早上|清晨|凌晨|中午|下午|晚上|傍晚|晚间)\s*$').firstMatch(prefixText);
  if (period == null) {
    return _SpanSlice(start: start, end: end, raw: text.substring(start, end));
  }
  final newStart = period.start;
  return _SpanSlice(
    start: newStart,
    end: end,
    raw: text.substring(newStart, end),
  );
}

_SpanSlice? _daypartSpanAfterDate(String text, int dateEnd) {
  if (dateEnd < 0 || dateEnd > text.length) return null;
  final suffix = text.substring(dateEnd);
  final match = RegExp(r'^\s*(上午|早上|清晨|中午|下午|晚上|傍晚|晚间)').firstMatch(suffix);
  if (match == null) return null;
  return _SpanSlice(
    start: dateEnd + match.start,
    end: dateEnd + match.end,
    raw: match.group(0)!,
  );
}

String _hourContext(String dateText, String timeText) {
  if ((dateText == '今晚' || dateText == '明晚') &&
      !RegExp(r'上午|早上|清晨|凌晨|中午|下午|晚上|傍晚|晚间|今晚|明晚').hasMatch(timeText)) {
    return '$dateText$timeText';
  }
  return timeText;
}

_DaypartTime? _daypartDefaultTime(String text) {
  if (RegExp(r'上午|早上|清晨').hasMatch(text)) {
    return const _DaypartTime(12, 0);
  }
  if (RegExp(r'中午').hasMatch(text)) {
    return const _DaypartTime(12, 0);
  }
  if (RegExp(r'下午').hasMatch(text)) {
    return const _DaypartTime(18, 0);
  }
  if (RegExp(r'晚上|今晚|明晚|傍晚|晚间').hasMatch(text)) {
    return const _DaypartTime(23, 59);
  }
  return null;
}
