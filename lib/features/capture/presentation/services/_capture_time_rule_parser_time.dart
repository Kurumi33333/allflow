part of 'capture_time_rule_parser.dart';

_TimeMatch? _firstTimeMatch(String text) {
  final cnHalf = RegExp(r'([零一二两三四五六七八九十\d]{1,3})\s*点半').firstMatch(text);
  if (cnHalf != null) {
    final h = _cnDigitsToInt(cnHalf.group(1)!);
    if (h != null) {
      final span = _expandTimeSpanWithPeriod(text, cnHalf.start, cnHalf.end);
      return _TimeMatch(
        hour: h.clamp(0, 23),
        minute: 30,
        start: span.start,
        end: span.end,
        raw: span.raw,
      );
    }
  }

  final cnDotMinute = RegExp(
    r'([零一二两三四五六七八九十\d]{1,3})\s*点\s*([零一二两三四五六七八九十\d]{1,2})\s*分?',
  ).firstMatch(text);
  if (cnDotMinute != null) {
    final h = _cnDigitsToInt(cnDotMinute.group(1)!);
    final m = _cnDigitsToInt(cnDotMinute.group(2)!);
    if (h != null && m != null) {
      final span = _expandTimeSpanWithPeriod(
        text,
        cnDotMinute.start,
        cnDotMinute.end,
      );
      return _TimeMatch(
        hour: h.clamp(0, 23),
        minute: m.clamp(0, 59),
        start: span.start,
        end: span.end,
        raw: span.raw,
      );
    }
  }

  final cnDotOnly = RegExp(r'([零一二两三四五六七八九十\d]{1,3})\s*点').firstMatch(text);
  if (cnDotOnly != null) {
    final h = _cnDigitsToInt(cnDotOnly.group(1)!);
    if (h != null) {
      final span =
          _expandTimeSpanWithPeriod(text, cnDotOnly.start, cnDotOnly.end);
      return _TimeMatch(
        hour: h.clamp(0, 23),
        minute: 0,
        start: span.start,
        end: span.end,
        raw: span.raw,
      );
    }
  }

  final hhmm = RegExp(r'(\d{1,2})\s*:\s*(\d{2})').firstMatch(text);
  if (hhmm != null) {
    final h = int.tryParse(hhmm.group(1)!);
    final m = int.tryParse(hhmm.group(2)!);
    if (h != null && m != null) {
      final span = _expandTimeSpanWithPeriod(text, hhmm.start, hhmm.end);
      return _TimeMatch(
        hour: h.clamp(0, 23),
        minute: m.clamp(0, 59),
        start: span.start,
        end: span.end,
        raw: span.raw,
      );
    }
  }

  return null;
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
  if (start <= 0 ||
      start > text.length ||
      end > text.length ||
      start >= end) {
    return _SpanSlice(
        start: start, end: end, raw: text.substring(start, end));
  }
  final prefixText = text.substring(0, start);
  final period =
      RegExp(r'(上午|早上|清晨|凌晨|中午|下午|晚上|傍晚|晚间)\s*$').firstMatch(prefixText);
  if (period == null) {
    return _SpanSlice(
        start: start, end: end, raw: text.substring(start, end));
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
