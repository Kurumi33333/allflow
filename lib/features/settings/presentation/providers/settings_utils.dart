import 'package:flutter/material.dart';

const fallbackReminderLeadMinutes = <int>[120];
const extraReminderLeadMinuteOptions = <int>[5, 10, 30, 360, 1440, 4320];
const allowedReminderLeadMinutes = <int>[
  ...fallbackReminderLeadMinutes,
  ...extraReminderLeadMinuteOptions,
];

String formatExtraReminderOptionLabel(int minutes) {
  return switch (minutes) {
    5 => '前5分钟',
    10 => '前十分钟',
    30 => '前半小时',
    360 => '前六小时',
    1440 => '前一天',
    4320 => '前三天',
    _ => formatReminderLead(minutes),
  };
}

String formatReminderLead(int minutes) {
  if (minutes <= 0) return '准时';
  final normalized = minutes < 0 ? 0 : minutes;
  final days = normalized ~/ (60 * 24);
  final hours = (normalized % (60 * 24)) ~/ 60;
  final mins = normalized % 60;
  final parts = <String>[];
  if (days > 0) {
    parts.add('$days 天');
  }
  if (hours > 0) {
    parts.add('$hours 小时');
  }
  if (mins > 0 || parts.isEmpty) {
    parts.add('$mins 分钟');
  }
  return '提前 ${parts.join(' ')}';
}

String formatTimeOfDayLabel(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

List<int> normalizeReminderLeadMinutes(List<int> values, List<int> fallback) {
  final normalized = <int>{};
  normalized.addAll(fallback);
  for (final value in values) {
    if (allowedReminderLeadMinutes.contains(value)) {
      normalized.add(value);
    }
  }
  final sorted = normalized.toList()..sort();
  return sorted.isEmpty ? List<int>.from(fallback) : sorted;
}
