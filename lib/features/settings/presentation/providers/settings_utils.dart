import 'package:flutter/material.dart';

String formatReminderLead(int minutes) {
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
  for (final value in values) {
    if (value >= 0) {
      normalized.add(value);
    }
  }
  final sorted = normalized.toList()..sort();
  return sorted.isEmpty ? List<int>.from(fallback) : sorted;
}
