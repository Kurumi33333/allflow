import 'package:intl/intl.dart';

const _relativeFutureDayLimit = 3;

String formatTaskSubtitle(DateTime dueAt, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);
  final diff = dueDay.difference(today).inDays;
  final hm = DateFormat('HH:mm', 'zh_CN').format(dueAt);

  if (diff == -1) return '昨天 $hm';
  final relative = _formatRelativeFutureDay(diff);
  if (relative != null) return '$relative $hm';

  return DateFormat('M月d日 HH:mm', 'zh_CN').format(dueAt);
}

String formatTimeOnly(DateTime dueAt) {
  return DateFormat('HH:mm', 'zh_CN').format(dueAt);
}

String formatSharedDue(DateTime dueAt, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final today = DateTime(current.year, current.month, current.day);
  final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);
  final diff = dueDay.difference(today).inDays;
  final hm = DateFormat('HH:mm', 'zh_CN').format(dueAt);

  final relative = _formatRelativeFutureDay(diff);
  if (relative != null) return '$relative $hm';

  return DateFormat('M月d日', 'zh_CN').format(dueAt);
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
