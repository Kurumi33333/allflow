import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';

/// 待办分组标题的强调色:逾期用错误色,其余用次要文字色。
Color pendingGroupColor(BuildContext context, PendingTimeBucket bucket) {
  if (bucket == PendingTimeBucket.overdue) {
    return AppColors.error
        .withValues(alpha: InboxPageTokens.overdueAccentAlpha);
  }
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;
}

/// 根据截止时间把任务归入逾期 / 今天 / 明天 / 之后。
PendingTimeBucket bucketForPendingTask(Task task, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final dueDay = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);
  if (dueDay.isBefore(today)) return PendingTimeBucket.overdue;
  if (dueDay == today) {
    return task.dueAt.isBefore(now)
        ? PendingTimeBucket.overdue
        : PendingTimeBucket.today;
  }
  if (dueDay == tomorrow) return PendingTimeBucket.tomorrow;
  return PendingTimeBucket.later;
}

String pendingBucketLabel(PendingTimeBucket bucket) {
  return switch (bucket) {
    PendingTimeBucket.overdue => '逾期',
    PendingTimeBucket.today => '今天',
    PendingTimeBucket.tomorrow => '明天',
    PendingTimeBucket.later => '之后',
  };
}

/// 由分桶结果派生待办行的时间展示(标签 / 颜色 / 是否逾期)。
PendingTimeMeta buildPendingTimeMeta(Task task, DateTime now) {
  final bucket = bucketForPendingTask(task, now);
  return switch (bucket) {
    PendingTimeBucket.overdue => PendingTimeMeta(
        label: formatTaskListTime(task.dueAt, now: now),
        color: AppColors.error
            .withValues(alpha: InboxPageTokens.overdueAccentAlpha),
        isOverdue: true,
      ),
    PendingTimeBucket.today || PendingTimeBucket.tomorrow => PendingTimeMeta(
        label: formatTaskListTime(task.dueAt, now: now),
        color: AppColors.primary,
        isOverdue: false,
      ),
    PendingTimeBucket.later => PendingTimeMeta(
        label: formatTaskListTime(task.dueAt, now: now),
        color: AppColors.primary,
        isOverdue: false,
      ),
  };
}

class PendingTimeMeta {
  const PendingTimeMeta({
    required this.label,
    required this.color,
    required this.isOverdue,
  });

  final String label;
  final Color color;
  final bool isOverdue;
}
