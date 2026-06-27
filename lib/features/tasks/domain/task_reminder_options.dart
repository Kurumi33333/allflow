import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';

const taskReminderPresetLeadMinutes = <int>[0, 5, 10, 30, 360, 1440, 4320];
const taskReminderRequiredLeadMinutes = fallbackReminderLeadMinutes;
const taskReminderCustomMinuteMax = 59;
const taskReminderCustomHourMax = 23;
const taskReminderCustomDayMax = 30;

enum TaskReminderCustomUnit {
  minute,
  hour,
  day,
}

String formatTaskReminderPresetLabel(int minutes) {
  return switch (minutes) {
    0 => '准时',
    5 => '前5分钟',
    10 => '前十分钟',
    30 => '前半小时',
    360 => '前六小时',
    1440 => '前一天',
    4320 => '前三天',
    _ => formatReminderLead(minutes),
  };
}

List<int> normalizeTaskReminderLeadMinutes(Iterable<int> values) {
  final normalized = <int>{};
  for (final value in values) {
    if (value >= 0) normalized.add(value);
  }
  return normalized.toList()..sort();
}

List<int> normalizeRequiredTaskReminderLeadMinutes(Iterable<int> values) {
  return normalizeTaskReminderLeadMinutes([
    ...fallbackReminderLeadMinutes,
    ...values,
  ]);
}

List<int> schedulableTaskReminderLeadMinutes({
  required DateTime dueAt,
  required DateTime now,
  required Iterable<int> leadMinutes,
}) {
  return normalizeRequiredTaskReminderLeadMinutes(leadMinutes)
      .where(
        (minutes) => !dueAt.subtract(Duration(minutes: minutes)).isBefore(now),
      )
      .toList();
}

int? parseTaskReminderCustomMinutes(String raw) {
  final minutes = int.tryParse(raw.trim());
  if (minutes == null || minutes <= 0) return null;
  return minutes;
}

String formatTaskReminderCustomUnit(TaskReminderCustomUnit unit) {
  return switch (unit) {
    TaskReminderCustomUnit.minute => '分钟',
    TaskReminderCustomUnit.hour => '小时',
    TaskReminderCustomUnit.day => '天',
  };
}

List<int> taskReminderCustomValuesForUnit(TaskReminderCustomUnit unit) {
  final max = switch (unit) {
    TaskReminderCustomUnit.minute => taskReminderCustomMinuteMax,
    TaskReminderCustomUnit.hour => taskReminderCustomHourMax,
    TaskReminderCustomUnit.day => taskReminderCustomDayMax,
  };
  return List<int>.generate(max, (index) => index + 1);
}

int taskReminderCustomValueToMinutes({
  required int value,
  required TaskReminderCustomUnit unit,
}) {
  return switch (unit) {
    TaskReminderCustomUnit.minute => value,
    TaskReminderCustomUnit.hour => value * 60,
    TaskReminderCustomUnit.day => value * 24 * 60,
  };
}
