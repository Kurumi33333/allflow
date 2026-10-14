import 'package:allflow/shared/widgets/app_time_picker.dart';
import 'package:flutter/material.dart';

Future<DateTime?> pickCaptureDueAt({
  required BuildContext context,
  required DateTime currentDueAt,
}) async {
  final now = DateTime.now();
  final firstDate = DateTime(now.year - 1, now.month, now.day);
  final lastDate = DateTime(now.year + 3, now.month, now.day);
  var initialDate = DateTime(
    currentDueAt.year,
    currentDueAt.month,
    currentDueAt.day,
  );
  if (initialDate.isBefore(firstDate)) initialDate = firstDate;
  if (initialDate.isAfter(lastDate)) initialDate = lastDate;

  final pickedDate = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
  );
  if (pickedDate == null || !context.mounted) return null;

  final pickedTime = await showAppTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(currentDueAt),
  );
  if (pickedTime == null || !context.mounted) return null;

  return DateTime(
    pickedDate.year,
    pickedDate.month,
    pickedDate.day,
    pickedTime.hour,
    pickedTime.minute,
  );
}

String formatCaptureDueAtHint(DateTime dueAt) {
  final month = dueAt.month.toString().padLeft(2, '0');
  final day = dueAt.day.toString().padLeft(2, '0');
  final hour = dueAt.hour.toString().padLeft(2, '0');
  final minute = dueAt.minute.toString().padLeft(2, '0');
  return '$month-$day $hour:$minute';
}
