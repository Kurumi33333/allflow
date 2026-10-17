import 'package:allflow/shared/widgets/app_date_time_picker.dart';
import 'package:flutter/material.dart';

Future<DateTime?> pickCaptureDueAt({
  required BuildContext context,
  required DateTime currentDueAt,
}) async {
  final now = DateTime.now();
  final firstDate = DateTime(now.year - 1, now.month, now.day);
  final lastDate = DateTime(now.year + 3, now.month, now.day);
  var initial = currentDueAt;
  if (initial.isBefore(firstDate)) initial = firstDate;
  if (initial.isAfter(lastDate)) initial = lastDate;

  final picked = await showAppDateTimePicker(
    context: context,
    initial: initial,
    minimum: firstDate,
    maximum: lastDate,
  );
  if (picked == null || !context.mounted) return null;
  return picked;
}

String formatCaptureDueAtHint(DateTime dueAt) {
  final month = dueAt.month.toString().padLeft(2, '0');
  final day = dueAt.day.toString().padLeft(2, '0');
  final hour = dueAt.hour.toString().padLeft(2, '0');
  final minute = dueAt.minute.toString().padLeft(2, '0');
  return '$month-$day $hour:$minute';
}
