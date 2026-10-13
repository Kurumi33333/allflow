part of 'capture_time_rule_parser.dart';

const _halfHourMinutes = 30;
const _minutesPerMinute = 1;
const _minutesPerHour = 60;
const _minutesPerDay = 1440;
const _minutesPerWeek = 10080;

_OffsetMatch? _firstOffsetMatch(String text, DateTime now) {
  final matches = _offsetMatches(text, now);
  if (matches.isEmpty) return null;

  final offset = matches.first;
  final extension = RegExp(
    r'^\s*再延\s*(?:(半\s*(?:个)?\s*(?:小时|钟头))|([零一二两三四五六七八九十百\d]+)\s*(?:个)?\s*(分钟|分|小时|钟头|天|日|周|星期|礼拜))',
  ).firstMatch(text.substring(offset.end));
  if (extension == null) return offset;

  final minutes = extension.group(1) != null
      ? _halfHourMinutes
      : (_cnDigitsToInt(extension.group(2)!) ?? 0) *
          (_offsetUnitMinutes(extension.group(3)!) ?? 0);
  if (minutes <= 0) return offset;

  final end = offset.end + extension.end;
  return _OffsetMatch(
    dueAt: offset.dueAt.add(Duration(minutes: minutes)),
    start: offset.start,
    end: end,
    raw: text.substring(offset.start, end),
  );
}

bool _isDayScaleOffset(String text) {
  final baseOffset = text.split('再延').first.trim();
  return RegExp(
    r'^(?:过\s*)?[零一二两三四五六七八九十百\d]+\s*(?:个)?\s*(?:天|日|周|星期|礼拜)(?:之后|以后|后)?$',
  ).hasMatch(baseOffset);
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

  void addCalendarCandidate(RegExpMatch match, int amount, String unit) {
    if (amount <= 0) return;
    final months = unit == '年' ? amount * 12 : amount;
    final monthIndex = now.month - 1 + months;
    final year = now.year + monthIndex ~/ 12;
    final month = monthIndex % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    final day = now.day > lastDay ? lastDay : now.day;
    candidates.add(
      _OffsetMatch(
        dueAt: DateTime(
          year,
          month,
          day,
          now.hour,
          now.minute,
          now.second,
          now.millisecond,
          now.microsecond,
        ),
        start: match.start,
        end: match.end,
        raw: match.group(0)!,
      ),
    );
  }

  final hourMinute = RegExp(
    r'([零一二两三四五六七八九十百\d]+)\s*(?:个)?\s*(?:小时|钟头)\s*(?:零|又)?\s*([零一二两三四五六七八九十百\d]+)\s*(?:分钟|分)\s*(?:之后|以后|后)',
  );
  for (final match in hourMinute.allMatches(text)) {
    final hours = _cnDigitsToInt(match.group(1)!);
    final minutes = _cnDigitsToInt(match.group(2)!);
    if (hours != null && minutes != null) {
      addCandidate(match, hours * _minutesPerHour + minutes);
    }
  }

  final leadingHalfHour = RegExp(r'半\s*(?:个)?\s*(?:小时|钟头)\s*(?:之后|以后|后)');
  for (final match in leadingHalfHour.allMatches(text)) {
    addCandidate(match, _halfHourMinutes);
  }

  final halfDay = RegExp(r'半\s*(?:个)?\s*天\s*(?:之后|以后|后)');
  for (final match in halfDay.allMatches(text)) {
    addCandidate(match, _minutesPerDay ~/ 2);
  }

  final numberAndHalfHour = RegExp(
    r'([零一二两三四五六七八九十百\d]+)\s*(?:个)?\s*半\s*(?:小时|钟头)\s*(?:之后|以后|后)',
  );
  for (final match in numberAndHalfHour.allMatches(text)) {
    final hours = _cnDigitsToInt(match.group(1)!);
    if (hours != null) {
      addCandidate(match, hours * _minutesPerHour + _halfHourMinutes);
    }
  }

  final trailingHalfHour = RegExp(
    r'([零一二两三四五六七八九十百\d]+)\s*(?:个)?\s*(?:小时|钟头)\s*半\s*(?:之后|以后|后)',
  );
  for (final match in trailingHalfHour.allMatches(text)) {
    final hours = _cnDigitsToInt(match.group(1)!);
    if (hours != null) {
      addCandidate(match, hours * _minutesPerHour + _halfHourMinutes);
    }
  }

  final decimalUnit = RegExp(
    r'(\d+(?:\.\d+)?)\s*(?:个)?\s*(分钟|分|小时|钟头|天|日|周|星期|礼拜|刻钟)\s*(?:之后|以后|后)',
  );
  for (final match in decimalUnit.allMatches(text)) {
    final value = double.tryParse(match.group(1)!);
    final unitMinutes = _offsetUnitMinutes(match.group(2)!);
    if (value != null && unitMinutes != null) {
      addCandidate(match, (value * unitMinutes).round());
    }
  }

  final integerUnit = RegExp(
    r'([零一二两三四五六七八九十百\d]+)\s*(?:个)?\s*(分钟|分|小时|钟头|天|日|周|星期|礼拜|刻钟)\s*(?:之后|以后|后)',
  );
  for (final match in integerUnit.allMatches(text)) {
    final value = _cnDigitsToInt(match.group(1)!);
    final unitMinutes = _offsetUnitMinutes(match.group(2)!);
    if (value != null && unitMinutes != null) {
      addCandidate(match, value * unitMinutes);
    }
  }

  final calendarUnit = RegExp(
    r'([零一二两三四五六七八九十百\d]+)\s*(?:个)?\s*(个月|月|年)\s*(?:之后|以后|后)',
  );
  for (final match in calendarUnit.allMatches(text)) {
    final value = _cnDigitsToInt(match.group(1)!);
    if (value != null) addCalendarCandidate(match, value, match.group(2)!);
  }

  final passTime = RegExp(
    r'(?:再)?过\s*([零一二两三四五六七八九十百\d]+)\s*(分钟|分|小时|钟头|天|日|周|星期|礼拜|刻钟)',
  );
  for (final match in passTime.allMatches(text)) {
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
    '周' || '星期' || '礼拜' => _minutesPerWeek,
    '刻钟' => 15,
    _ => null,
  };
}
