enum TaskRecurrenceType { daily, weekly, monthly, custom }

enum TaskRecurrenceUnit { day, week, month }

class TaskRecurrenceRule {
  const TaskRecurrenceRule._({
    required this.type,
    required this.interval,
    required this.unit,
  });

  factory TaskRecurrenceRule.daily() => const TaskRecurrenceRule._(
        type: TaskRecurrenceType.daily,
        interval: 1,
        unit: TaskRecurrenceUnit.day,
      );

  factory TaskRecurrenceRule.weekly() => const TaskRecurrenceRule._(
        type: TaskRecurrenceType.weekly,
        interval: 1,
        unit: TaskRecurrenceUnit.week,
      );

  factory TaskRecurrenceRule.monthly() => const TaskRecurrenceRule._(
        type: TaskRecurrenceType.monthly,
        interval: 1,
        unit: TaskRecurrenceUnit.month,
      );

  factory TaskRecurrenceRule.custom({
    required int interval,
    required TaskRecurrenceUnit unit,
  }) {
    return TaskRecurrenceRule._(
      type: TaskRecurrenceType.custom,
      interval: interval < 1 ? 1 : interval,
      unit: unit,
    );
  }

  final TaskRecurrenceType type;
  final int interval;
  final TaskRecurrenceUnit unit;

  DateTime nextDueAt(DateTime from) {
    return switch (unit) {
      TaskRecurrenceUnit.day => from.add(Duration(days: interval)),
      TaskRecurrenceUnit.week => from.add(Duration(days: interval * 7)),
      TaskRecurrenceUnit.month => _addMonthsClamped(from, interval),
    };
  }

  DateTime nextDueAtAfter(DateTime from, DateTime after) {
    var next = nextDueAt(from);
    while (!next.isAfter(after)) {
      next = nextDueAt(next);
    }
    return next;
  }

  String get label {
    if (type == TaskRecurrenceType.daily) return '每天';
    if (type == TaskRecurrenceType.weekly) return '每周';
    if (type == TaskRecurrenceType.monthly) return '每月';
    return '每 $interval ${unit.label}';
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'interval': interval,
      'unit': unit.name,
    };
  }

  static TaskRecurrenceRule? fromJson(Object? value) {
    if (value is! Map) return null;
    final typeName = value['type'] as String?;
    final type = TaskRecurrenceType.values.firstWhere(
      (item) => item.name == typeName,
      orElse: () => TaskRecurrenceType.custom,
    );
    final unitName = value['unit'] as String?;
    final fallbackUnit = switch (type) {
      TaskRecurrenceType.daily => TaskRecurrenceUnit.day,
      TaskRecurrenceType.weekly => TaskRecurrenceUnit.week,
      TaskRecurrenceType.monthly => TaskRecurrenceUnit.month,
      TaskRecurrenceType.custom => TaskRecurrenceUnit.day,
    };
    final unit = TaskRecurrenceUnit.values.firstWhere(
      (item) => item.name == unitName,
      orElse: () => fallbackUnit,
    );
    final rawInterval = value['interval'];
    final interval = rawInterval is int
        ? rawInterval
        : rawInterval is num
            ? rawInterval.toInt()
            : 1;
    return switch (type) {
      TaskRecurrenceType.daily => TaskRecurrenceRule.daily(),
      TaskRecurrenceType.weekly => TaskRecurrenceRule.weekly(),
      TaskRecurrenceType.monthly => TaskRecurrenceRule.monthly(),
      TaskRecurrenceType.custom => TaskRecurrenceRule.custom(
          interval: interval,
          unit: unit,
        ),
    };
  }
}

extension TaskRecurrenceUnitLabel on TaskRecurrenceUnit {
  String get label {
    return switch (this) {
      TaskRecurrenceUnit.day => '天',
      TaskRecurrenceUnit.week => '周',
      TaskRecurrenceUnit.month => '月',
    };
  }
}

DateTime _addMonthsClamped(DateTime from, int months) {
  final monthIndex = from.month - 1 + months;
  final year = from.year + monthIndex ~/ 12;
  final month = monthIndex % 12 + 1;
  final day = from.day.clamp(1, _daysInMonth(year, month));
  return DateTime(
    year,
    month,
    day,
    from.hour,
    from.minute,
    from.second,
    from.millisecond,
    from.microsecond,
  );
}

int _daysInMonth(int year, int month) {
  return DateTime(year, month + 1, 0).day;
}
