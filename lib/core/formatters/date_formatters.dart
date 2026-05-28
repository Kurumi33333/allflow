import 'package:intl/intl.dart';

String formatTaskSubtitle(DateTime dueAt) {
  final today =
      DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);
  final diff = dueDay.difference(today).inDays;
  final hm = DateFormat('HH:mm', 'zh_CN').format(dueAt);

  if (diff == -1) return '昨天 $hm';
  if (diff == 0) return '今天 $hm';
  if (diff == 1) return '明天 $hm';

  return DateFormat('M月d日 HH:mm', 'zh_CN').format(dueAt);
}

String formatTimeOnly(DateTime dueAt) {
  return DateFormat('HH:mm', 'zh_CN').format(dueAt);
}

String formatSharedDue(DateTime dueAt) {
  final today =
      DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);
  final diff = dueDay.difference(today).inDays;
  final hm = DateFormat('HH:mm', 'zh_CN').format(dueAt);

  if (diff == 0) return '今天 $hm';
  if (diff == 1) return '明天 $hm';

  return DateFormat('M月d日', 'zh_CN').format(dueAt);
}
