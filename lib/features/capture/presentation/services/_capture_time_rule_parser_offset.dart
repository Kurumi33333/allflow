part of 'capture_time_rule_parser.dart';

const _halfHourMinutes = 30;
const _minutesPerMinute = 1;
const _minutesPerHour = 60;
const _minutesPerDay = 1440;
const _minutesPerWeek = 10080;

_OffsetMatch? _firstOffsetMatch(String text, DateTime now) {
  final matches = _offsetMatches(text, now);
  return matches.isEmpty ? null : matches.first;
}

int _countOffsetAnchors(String text) {
  return _offsetMatches(text, DateTime(2000)).length;
}

List<_OffsetMatch> _offsetMatches(String text, DateTime now) {
  final candidates = <_OffsetMatch>[];

  void addCandidate(RegExpMatch match, int minutes) {
    if (minutes <= 0) return;
    candidates.add(
      _OffsetMatch(
        dueAt: now.add(Duration(minutes: minutes)),
        start: match.start,
        end: match.end,
        raw: match.group(0)!,
      ),
    );
  }

  final hourMinute = RegExp(
    r'([零一二两三四五六七八九十百\d]+)\s*(?:个)?\s*(?:小时|钟头)\s*(?:零|又)?\s*([零一二两三四五六七八九十百\d]+)\s*(?:分钟|分)\s*后',
  );
  for (final match in hourMinute.allMatches(text)) {
    final hours = _cnDigitsToInt(match.group(1)!);
    final minutes = _cnDigitsToInt(match.group(2)!);
    if (hours != null && minutes != null) {
      addCandidate(match, hours * _minutesPerHour + minutes);
    }
  }

  final leadingHalfHour = RegExp(r'半\s*(?:个)?\s*(?:小时|钟头)\s*后');
  for (final match in leadingHalfHour.allMatches(text)) {
    addCandidate(match, _halfHourMinutes);
  }

  final numberAndHalfHour = RegExp(
    r'([零一二两三四五六七八九十百\d]+)\s*(?:个)?\s*半\s*(?:小时|钟头)\s*后',
  );
  for (final match in numberAndHalfHour.allMatches(text)) {
    final hours = _cnDigitsToInt(match.group(1)!);
    if (hours != null) {
      addCandidate(match, hours * _minutesPerHour + _halfHourMinutes);
    }
  }

  final trailingHalfHour = RegExp(
    r'([零一二两三四五六七八九十百\d]+)\s*(?:个)?\s*(?:小时|钟头)\s*半\s*后',
  );
  for (final match in trailingHalfHour.allMatches(text)) {
    final hours = _cnDigitsToInt(match.group(1)!);
    if (hours != null) {
      addCandidate(match, hours * _minutesPerHour + _halfHourMinutes);
    }
  }

  final decimalUnit = RegExp(
    r'(\d+(?:\.\d+)?)\s*(?:个)?\s*(分钟|分|小时|钟头|天|日|周|星期)\s*后',
  );
  for (final match in decimalUnit.allMatches(text)) {
    final value = double.tryParse(match.group(1)!);
    final unitMinutes = _offsetUnitMinutes(match.group(2)!);
    if (value != null && unitMinutes != null) {
      addCandidate(match, (value * unitMinutes).round());
    }
  }

  final integerUnit = RegExp(
    r'([零一二两三四五六七八九十百\d]+)\s*(?:个)?\s*(分钟|分|小时|钟头|天|日|周|星期)\s*后',
  );
  for (final match in integerUnit.allMatches(text)) {
    final value = _cnDigitsToInt(match.group(1)!);
    final unitMinutes = _offsetUnitMinutes(match.group(2)!);
    if (value != null && unitMinutes != null) {
      addCandidate(match, value * unitMinutes);
    }
  }

  candidates.sort((a, b) {
    final startCompare = a.start.compareTo(b.start);
    if (startCompare != 0) return startCompare;
    return (b.end - b.start).compareTo(a.end - a.start);
  });

  final matches = <_OffsetMatch>[];
  for (final candidate in candidates) {
    final overlaps = matches.any(
      (match) => candidate.start < match.end && candidate.end > match.start,
    );
    if (!overlaps) matches.add(candidate);
  }
  return matches;
}

int? _offsetUnitMinutes(String unit) {
  return switch (unit) {
    '分' || '分钟' => _minutesPerMinute,
    '小时' || '钟头' => _minutesPerHour,
    '天' || '日' => _minutesPerDay,
    '周' || '星期' => _minutesPerWeek,
    _ => null,
  };
}
