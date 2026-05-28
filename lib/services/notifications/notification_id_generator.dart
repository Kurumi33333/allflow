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
  static int overdue(String taskId) => generate(taskId, 'overdue');
}
