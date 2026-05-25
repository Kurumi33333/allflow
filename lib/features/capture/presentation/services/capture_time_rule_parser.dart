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
      var hour = 18;
      var minute = 0;
      if (timeMatch != null) {
        spans.add(
          CaptureMatchedSpan(
            start: timeMatch.start,
            end: timeMatch.end,
            text: timeMatch.raw,
            type: 'time',
          ),
        );
        hour = _to24Hour(timeMatch.hour, normalized);
        minute = timeMatch.minute;
      }
      dueAt = DateTime(
        dateMatch.date.year,
        dateMatch.date.month,
        dateMatch.date.day,
        hour,
        minute,
      );
      confidence = timeMatch == null
          ? CaptureParseConfidence.medium
          : CaptureParseConfidence.high;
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
        _to24Hour(timeMatch.hour, normalized),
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
        confidence != CaptureParseConfidence.none;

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
    if (text.contains('\n')) return false;
    return !RegExp(r'[，、;]|并且|然后').hasMatch(text);
  }

  _DateMatch? _firstDateMatch(String text, DateTime now) {
    final relative = RegExp(r'(今天|明天|后天)').firstMatch(text);
    if (relative != null) {
      final token = relative.group(1)!;
      final shift = switch (token) {
        '今天' => 0,
        '明天' => 1,
        '后天' => 2,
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

    final week = RegExp(r'下周([一二三四五六日天])').firstMatch(text);
    if (week != null) {
      final weekday = _weekdayFromCn(week.group(1)!);
      final nowDate = DateTime(now.year, now.month, now.day);
      final current = nowDate.weekday;
      final delta = (7 - current + weekday) % 7 + 7;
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
    final hhmm = RegExp(r'(\d{1,2})\s*:\s*(\d{2})').firstMatch(text);
    if (hhmm != null) {
      final h = int.tryParse(hhmm.group(1)!);
      final m = int.tryParse(hhmm.group(2)!);
      if (h != null && m != null) {
        return _TimeMatch(
          hour: h.clamp(0, 23),
          minute: m.clamp(0, 59),
          start: hhmm.start,
          end: hhmm.end,
          raw: hhmm.group(0)!,
        );
      }
    }

    final half = RegExp(r'(\d{1,2})\s*点半').firstMatch(text);
    if (half != null) {
      final h = int.tryParse(half.group(1)!);
      if (h != null) {
        return _TimeMatch(
          hour: h.clamp(0, 23),
          minute: 30,
          start: half.start,
          end: half.end,
          raw: half.group(0)!,
        );
      }
    }

    final dotMinute =
        RegExp(r'(\d{1,2})\s*点\s*(\d{1,2})\s*分?').firstMatch(text);
    if (dotMinute != null) {
      final h = int.tryParse(dotMinute.group(1)!);
      final m = int.tryParse(dotMinute.group(2)!);
      if (h != null && m != null) {
        return _TimeMatch(
          hour: h.clamp(0, 23),
          minute: m.clamp(0, 59),
          start: dotMinute.start,
          end: dotMinute.end,
          raw: dotMinute.group(0)!,
        );
      }
    }

    final dotOnly = RegExp(r'(\d{1,2})\s*点').firstMatch(text);
    if (dotOnly != null) {
      final h = int.tryParse(dotOnly.group(1)!);
      if (h != null) {
        return _TimeMatch(
          hour: h.clamp(0, 23),
          minute: 0,
          start: dotOnly.start,
          end: dotOnly.end,
          raw: dotOnly.group(0)!,
        );
      }
    }

    return null;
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
    result = result.replaceAll(RegExp(r'(截止|提醒|在|于)\s*'), ' ');
    result = result.replaceAll(RegExp(r'\s+'), ' ').trim();
    return result;
  }

  int _to24Hour(int hour, String text) {
    var h = hour.clamp(0, 23);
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
