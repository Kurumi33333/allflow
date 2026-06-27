import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/services/notifications/notification_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizes reminders to fallback plus selectable extra options only',
      () {
    final normalized = normalizeReminderLeadMinutes(
      const [5, 10, 30, 360, 1440, 4320, 999],
      fallbackReminderLeadMinutes,
    );

    expect(normalized, containsAll(<int>[0, 5, 10, 30, 360, 1440, 4320]));
    expect(normalized, isNot(contains(999)));
    expect(fallbackReminderLeadMinutes, <int>[0]);
    expect(extraReminderLeadMinuteOptions, contains(1440));
  });

  test('scheduler skips reminder leads that would fire in the past', () {
    final now = DateTime(2026, 6, 9, 10);
    final dueAt = DateTime(2026, 6, 9, 12);

    expect(
      NotificationScheduler.schedulableLeadMinutes(
        dueAt: dueAt,
        now: now,
        leadMinutes: const [0, 5, 10, 30, 120, 360, 1440, 4320],
      ),
      <int>[0, 5, 10, 30, 120],
    );
  });

  test('scheduler includes required on-time fallback when lead list is empty',
      () {
    final now = DateTime(2026, 6, 9, 10);
    final dueAt = DateTime(2026, 6, 9, 12);

    expect(
      NotificationScheduler.schedulableLeadMinutes(
        dueAt: dueAt,
        now: now,
        leadMinutes: const [],
      ),
      <int>[0],
    );
  });

  test('task reminders dedupe duplicate on-time selections', () {
    expect(
      normalizeTaskReminderLeadMinutes(const [0, 0, 5, 5, -1]),
      <int>[0, 5],
    );
  });

  test('required task reminders always include fallback on-time reminder', () {
    expect(normalizeRequiredTaskReminderLeadMinutes(const []), <int>[0]);
    expect(normalizeRequiredTaskReminderLeadMinutes(const [5]), <int>[0, 5]);
  });
}
