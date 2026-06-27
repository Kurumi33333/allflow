import 'package:intl/intl.dart';

const _immediateMinuteWindow = 1;
const _relativeMinuteLimit = 59;
const _relativeFutureDayLimit = 3;
const _weekdayFutureDayLimit = 7;

String formatTaskListTime(DateTime dueAt, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final difference = dueAt.difference(current);

  if (difference.isNegative) {
    final overdue = current.difference(dueAt);
    if (overdue.inMinutes < _immediateMinuteWindow) return '刚刚过期';
    if (overdue.inMinutes <= _relativeMinuteLimit) {
      return '${overdue.inMinutes}分钟前';
    }
    if (_isSameDay(dueAt, current)) {
      return '${overdue.inHours}小时前';
    }
    if (overdue.inDays >= 1 && overdue.inDays <= _weekdayFutureDayLimit) {
      return '${overdue.inDays}天前';
    }
    return _formatDatedTime(dueAt, current);
  }

  if (difference.inMinutes < _immediateMinuteWindow) return '现在';
  if (difference.inMinutes <= _relativeMinuteLimit) {
    return '${difference.inMinutes}分钟后';
  }

  final dayDiff = _dateOnly(dueAt).difference(_dateOnly(current)).inDays;
  final time = _formatPeriodTime(dueAt);
  return switch (dayDiff) {
    0 => '今天 $time',
    1 => '明天 $time',
    2 => '后天 $time',
    >= 3 && <= _weekdayFutureDayLimit =>
      '${DateFormat('E', 'zh_CN').format(dueAt)} $time',
    _ => _formatDatedTime(dueAt, current),
  };
}

String formatTaskSubtitle(DateTime dueAt, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final diff = _dateOnly(dueAt).difference(_dateOnly(current)).inDays;
  final time = _formatPeriodTime(dueAt);

  if (diff == -1) return '昨天 $time';
  final relative = _formatRelativeFutureDay(diff);
  if (relative != null) return '$relative $time';

  return '${DateFormat('M月d日', 'zh_CN').format(dueAt)} $time';
}

String formatPeriodTime(DateTime dueAt) {
  return _formatPeriodTime(dueAt);
}

String formatSharedDue(DateTime dueAt, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final diff = _dateOnly(dueAt).difference(_dateOnly(current)).inDays;
  final time = _formatPeriodTime(dueAt);

  final relative = _formatRelativeFutureDay(diff);
  if (relative != null) return '$relative $time';

  return '${DateFormat('M月d日', 'zh_CN').format(dueAt)} $time';
}

String _formatPeriodTime(DateTime dueAt) {
  final period = dueAt.hour < 12 ? '上午' : '下午';
  final hour = dueAt.hour == 0
      ? 0
      : dueAt.hour % 12 == 0
          ? 12
          : dueAt.hour % 12;
  final minute = dueAt.minute.toString().padLeft(2, '0');
  return '$period$hour:$minute';
}

String _formatDatedTime(DateTime dueAt, DateTime current) {
  final pattern = dueAt.year == current.year ? 'M月d日' : 'y年M月d日';
  return '${DateFormat(pattern, 'zh_CN').format(dueAt)} ${_formatPeriodTime(dueAt)}';
}

DateTime _dateOnly(DateTime dateTime) {
  return DateTime(dateTime.year, dateTime.month, dateTime.day);
}

bool _isSameDay(DateTime left, DateTime right) {
  return left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}

String? _formatRelativeFutureDay(int dayDiff) {
  if (dayDiff < 0 || dayDiff > _relativeFutureDayLimit) return null;
  return switch (dayDiff) {
    0 => '今天',
    1 => '明天',
    2 => '后天',
    3 => '三天后',
    _ => null,
  };
}
