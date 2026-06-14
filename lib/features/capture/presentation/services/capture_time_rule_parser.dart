enum CaptureInputSource { typed, voice }

enum CaptureParseConfidence { none, low, medium, high }

class CaptureMatchedSpan {
  const CaptureMatchedSpan({
    required this.start,
    required this.end,
    required this.text,
    required this.type,
  });

  final int start;
  final int end;
  final String text;
  final String type;
}

class CaptureParseResult {
  const CaptureParseResult({
    required this.rawText,
    required this.cleanedText,
    required this.confidence,
    required this.matchedSpans,
    required this.isSingleTaskCandidate,
    required this.canDirectCreate,
    this.dueAt,
  });

  final String rawText;
  final String cleanedText;
  final DateTime? dueAt;
  final CaptureParseConfidence confidence;
  final List<CaptureMatchedSpan> matchedSpans;
  final bool isSingleTaskCandidate;
  final bool canDirectCreate;
}

class CaptureTimeRuleParser {
  const CaptureTimeRuleParser();

  CaptureParseResult parse(
    String input, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final normalized = _normalize(input);
    final isSingleTaskCandidate = _isSingleTaskCandidate(normalized);
    if (normalized.isEmpty) {
      return CaptureParseResult(
        rawText: input,
        cleanedText: '',
        dueAt: null,
        confidence: CaptureParseConfidence.none,
        matchedSpans: const [],
        isSingleTaskCandidate: isSingleTaskCandidate,
        canDirectCreate: false,
      );
    }

    final dateMatch = _firstDateMatch(normalized, reference);
    final timeMatch = _firstTimeMatch(normalized);
    final spans = <CaptureMatchedSpan>[];
    DateTime? dueAt;
    CaptureParseConfidence confidence = CaptureParseConfidence.none;

    if (dateMatch != null) {
      spans.add(
        CaptureMatchedSpan(
          start: dateMatch.start,
          end: dateMatch.end,
          text: dateMatch.raw,
          type: dateMatch.type,
        ),
      );
      var hour = 23;
      var minute = 59;
      var hasExactTime = false;
      if (timeMatch != null) {
        spans.add(
          CaptureMatchedSpan(
            start: timeMatch.start,
            end: timeMatch.end,
            text: timeMatch.raw,
            type: 'time',
          ),
        );
        final hourContext = _hourContext(dateMatch.raw, timeMatch.raw);
        hour = _to24Hour(timeMatch.hour, hourContext);
        minute = timeMatch.minute;
        hasExactTime = true;
      } else {
        final daypartSpan = _daypartSpanAfterDate(normalized, dateMatch.end);
        final daypartTime =
            _daypartDefaultTime('${dateMatch.raw}${daypartSpan?.raw ?? ''}');
        if (daypartTime != null) {
          hour = daypartTime.hour;
          minute = daypartTime.minute;
          if (daypartSpan != null) {
            spans.add(
              CaptureMatchedSpan(
                start: daypartSpan.start,
                end: daypartSpan.end,
                text: daypartSpan.raw,
                type: 'daypart',
              ),
            );
          }
        }
      }
      dueAt = DateTime(
        dateMatch.date.year,
        dateMatch.date.month,
        dateMatch.date.day,
        hour,
        minute,
      );
      confidence = hasExactTime
          ? CaptureParseConfidence.high
          : CaptureParseConfidence.medium;
    } else if (timeMatch != null) {
      spans.add(
        CaptureMatchedSpan(
          start: timeMatch.start,
          end: timeMatch.end,
          text: timeMatch.raw,
          type: 'time',
        ),
      );
      final date = DateTime(reference.year, reference.month, reference.day);
      var candidate = DateTime(
        date.year,
        date.month,
        date.day,
        _to24Hour(timeMatch.hour, timeMatch.raw),
        timeMatch.minute,
      );
      if (candidate.isBefore(reference)) {
        candidate = candidate.add(const Duration(days: 1));
      }
      dueAt = candidate;
      confidence = CaptureParseConfidence.low;
    }

    final cleanedText = _cleanText(normalized, spans);
    final canDirectCreate = isSingleTaskCandidate &&
        dueAt != null &&
        cleanedText.isNotEmpty &&
        confidence == CaptureParseConfidence.high;

    return CaptureParseResult(
      rawText: input,
      cleanedText: cleanedText,
      dueAt: dueAt,
      confidence: confidence,
      matchedSpans: spans,
      isSingleTaskCandidate: isSingleTaskCandidate,
      canDirectCreate: canDirectCreate,
    );
  }

  String _normalize(String input) {
    return input
        .replaceAll('：', ':')
        .replaceAll('；', ';')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _isSingleTaskCandidate(String text) {
    if (RegExp(r'[，、;]|并且|然后').hasMatch(text)) {
      return false;
    }
    if (_countDateAnchors(text) > 1) {
      return false;
    }
    return true;
  }

  int _countDateAnchors(String text) {
    var count = 0;
    count += RegExp(r'(今天|明天|后天|大后天|今晚|明晚)').allMatches(text).length;
    count += RegExp(r'(?:(?:本|这|这个|下)周|周)[一二三四五六日天]').allMatches(text).length;
    count += RegExp(r'\d{4}[-/.]\d{1,2}[-/.]\d{1,2}').allMatches(text).length;
    count += RegExp(r'\d{1,2}月\d{1,2}日?').allMatches(text).length;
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

    final week = RegExp(r'((?:本|这|这个|下)周|周)([一二三四五六日天])').firstMatch(text);
    if (week != null) {
      final prefix = week.group(1) ?? '';
      final weekday = _weekdayFromCn(week.group(2)!);
      final nowDate = DateTime(now.year, now.month, now.day);
      final current = nowDate.weekday;
      var delta = (weekday - current + 7) % 7;
      if (prefix == '下周') {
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

    final monthDay = RegExp(r'(\d{1,2})月(\d{1,2})日?').firstMatch(text);
    if (monthDay != null) {
      final m = int.tryParse(monthDay.group(1)!);
      final d = int.tryParse(monthDay.group(2)!);
      var year = now.year;
      var date = _safeDate(year, m, d);
      if (date != null &&
          date.isBefore(DateTime(now.year, now.month, now.day))) {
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

    return null;
  }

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

  String _cleanText(String text, List<CaptureMatchedSpan> spans) {
    var result = text;
    final sorted = [...spans]..sort((a, b) => b.start.compareTo(a.start));
    for (final span in sorted) {
      if (span.start >= 0 &&
          span.end <= result.length &&
          span.start < span.end) {
        result = result.replaceRange(span.start, span.end, ' ');
      }
    }
    result = result
        .replaceAll(RegExp(r'^\s*(截止|提醒)\s*'), ' ')
        .replaceAll(RegExp(r'\s*(前|之前)\s*$'), ' ');
    result = result.replaceAll(RegExp(r'\s+'), ' ').trim();
    return result;
  }

  int _to24Hour(int hour, String text) {
    var h = hour.clamp(0, 23);
    if (RegExp(r'凌晨\s*12点|午夜\s*12点').hasMatch(text)) return 0;
    if (RegExp(r'中午\s*12点').hasMatch(text)) return 12;
    if (RegExp(r'晚上\s*12点|今晚\s*12点').hasMatch(text)) return 23;
    final hasPm = RegExp(r'下午|晚上|傍晚|晚间').hasMatch(text);
    final hasNoon = RegExp(r'中午').hasMatch(text);
    final hasAm = RegExp(r'上午|早上|清晨|凌晨').hasMatch(text);
    if (hasPm || hasNoon) {
      if (h < 12) h += 12;
    } else if (hasAm && h == 12) {
      h = 0;
    }
    return h;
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
}

class _SpanSlice {
  const _SpanSlice({
    required this.start,
    required this.end,
    required this.raw,
  });

  final int start;
  final int end;
  final String raw;
}

class _DateMatch {
  const _DateMatch({
    required this.date,
    required this.start,
    required this.end,
    required this.raw,
    required this.type,
  });

  final DateTime date;
  final int start;
  final int end;
  final String raw;
  final String type;
}

class _TimeMatch {
  const _TimeMatch({
    required this.hour,
    required this.minute,
    required this.start,
    required this.end,
    required this.raw,
  });

  final int hour;
  final int minute;
  final int start;
  final int end;
  final String raw;
}

class _DaypartTime {
  const _DaypartTime(this.hour, this.minute);

  final int hour;
  final int minute;
}
