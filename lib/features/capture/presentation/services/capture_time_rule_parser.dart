part '_capture_time_rule_parser_date.dart';
part '_capture_time_rule_parser_offset.dart';
part '_capture_time_rule_parser_time.dart';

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

    final offsetMatch = _firstOffsetMatch(normalized, reference);
    final dateMatch = _firstDateMatch(normalized, reference);
    final timeMatch = _firstTimeMatch(normalized);
    final spans = <CaptureMatchedSpan>[];
    DateTime? dueAt;
    CaptureParseConfidence confidence = CaptureParseConfidence.none;

    if (offsetMatch != null) {
      spans.add(
        CaptureMatchedSpan(
          start: offsetMatch.start,
          end: offsetMatch.end,
          text: offsetMatch.raw,
          type: 'relative_offset',
        ),
      );
      dueAt = offsetMatch.dueAt;
      confidence = CaptureParseConfidence.high;
    } else if (dateMatch != null) {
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
        final context = _hourContext(dateMatch.raw, timeMatch.raw);
        hour = to24Hour(timeMatch.hour, context);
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
        to24Hour(timeMatch.hour, timeMatch.raw),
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
    if (_countOffsetAnchors(text) > 1) {
      return false;
    }
    if (_countTimeAnchors(text) > 1) {
      return false;
    }
    return true;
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

  static int to24Hour(int hour, String text) {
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

class _OffsetMatch {
  const _OffsetMatch({
    required this.dueAt,
    required this.start,
    required this.end,
    required this.raw,
  });

  final DateTime dueAt;
  final int start;
  final int end;
  final String raw;
}

class _DaypartTime {
  const _DaypartTime(this.hour, this.minute);

  final int hour;
  final int minute;
}
