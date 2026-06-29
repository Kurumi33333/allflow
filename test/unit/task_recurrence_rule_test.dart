import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('daily weekly monthly rules compute next due time', () {
    final dueAt = DateTime(2026, 6, 29, 8, 30);

    expect(TaskRecurrenceRule.daily().nextDueAt(dueAt),
        DateTime(2026, 6, 30, 8, 30));
    expect(TaskRecurrenceRule.weekly().nextDueAt(dueAt),
        DateTime(2026, 7, 6, 8, 30));
    expect(TaskRecurrenceRule.monthly().nextDueAt(dueAt),
        DateTime(2026, 7, 29, 8, 30));
  });

  test('monthly rule clamps month end', () {
    final dueAt = DateTime(2026, 1, 31, 22, 15);

    expect(TaskRecurrenceRule.monthly().nextDueAt(dueAt),
        DateTime(2026, 2, 28, 22, 15));
  });

  test('custom rule serializes and formats label', () {
    final rule = TaskRecurrenceRule.custom(
      interval: 2,
      unit: TaskRecurrenceUnit.week,
    );

    final restored = TaskRecurrenceRule.fromJson(rule.toJson());

    expect(restored?.type, TaskRecurrenceType.custom);
    expect(restored?.interval, 2);
    expect(restored?.unit, TaskRecurrenceUnit.week);
    expect(restored?.label, '每 2 周');
    expect(restored?.nextDueAt(DateTime(2026, 6, 29, 8)),
        DateTime(2026, 7, 13, 8));
  });

  test('nextDueAtAfter skips old occurrences', () {
    final rule = TaskRecurrenceRule.daily();

    expect(
      rule.nextDueAtAfter(
        DateTime(2026, 6, 26, 8),
        DateTime(2026, 6, 29, 9),
      ),
      DateTime(2026, 6, 30, 8),
    );
  });
}
