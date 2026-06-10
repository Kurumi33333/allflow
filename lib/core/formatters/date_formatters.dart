import 'package:intl/intl.dart';

const _relativeFutureDayLimit = 3;

String formatTaskSubtitle(DateTime dueAt, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);
  final diff = dueDay.difference(today).inDays;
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
  final today = DateTime(current.year, current.month, current.day);
  final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);
  final diff = dueDay.difference(today).inDays;
  final time = _formatPeriodTime(dueAt);

  final relative = _formatRelativeFutureDay(diff);
  if (relative != null) return '$relative $time';

  return '${DateFormat('M月d日', 'zh_CN').format(dueAt)} $time';
}

String _formatPeriodTime(DateTime dueAt) {
  final period = dueAt.hour < 12 ? '上午' : '下午';
  final hour = dueAt.hour % 12 == 0 ? 12 : dueAt.hour % 12;
  final minute = dueAt.minute.toString().padLeft(2, '0');
  return '$period$hour:$minute';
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
