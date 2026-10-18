import 'package:allflow/shared/widgets/app_date_time_picker.dart';
import 'package:flutter/material.dart';

/// 24-hour time wheel in the shared iOS-style picker sheet.
Future<TimeOfDay?> showAppTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
}) async {
  final now = DateTime.now();
  final picked = await showAppDateTimePicker(
    context: context,
    mode: AppDateTimePickerMode.time,
    initial: DateTime(
      now.year,
      now.month,
      now.day,
      initialTime.hour,
      initialTime.minute,
    ),
  );
  return picked == null ? null : TimeOfDay.fromDateTime(picked);
}
