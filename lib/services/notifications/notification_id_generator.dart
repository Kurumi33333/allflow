class NotificationIdGenerator {
  /// Generate a deterministic notification ID from task ID and reminder type.
  /// Uses a simple hash to stay within int32 range for Android.
  static int generate(String taskId, String reminderType) {
    final combined = '$taskId:$reminderType';
    var hash = 0;
    for (var i = 0; i < combined.length; i++) {
      hash = ((hash << 5) - hash + combined.codeUnitAt(i)) & 0x7FFFFFFF;
    }
    return hash;
  }

  static int dayBefore(String taskId) => generate(taskId, 'day_before');
  static int twoHoursBefore(String taskId) =>
      generate(taskId, 'two_hours_before');
  static int leadBefore(String taskId, int minutes) {
    return switch (minutes) {
      1440 => dayBefore(taskId),
      120 => twoHoursBefore(taskId),
      _ => generate(taskId, 'lead_before_$minutes'),
    };
  }

  static int overdue(String taskId) => generate(taskId, 'overdue');
  static int debugTest() => generate('_debug', 'test_notification');
}
