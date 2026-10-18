import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_stat_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 我的页账号卡下方的统计方块：待完成、今日完成、空间。仅展示，不可点击。
class ProfileStatTiles extends ConsumerWidget {
  const ProfileStatTiles({super.key});

  static const pendingKey = ValueKey('profile-stat-pending');
  static const completedTodayKey = ValueKey('profile-stat-completed-today');
  static const spacesKey = ValueKey('profile-stat-spaces');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final tileColor = AppColors.of(context).secondaryFill;
    final tasks = ref.watch(todayTasksProvider);
    final buckets = ref.watch(inboxBucketsProvider);
    final spaces = ref.watch(spacesProvider);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayActivity = ref.watch(
      activityTasksProvider(
          (today, DateTime(now.year, now.month, now.day + 1))),
    );
    final completedToday =
        (todayActivity.valueOrNull ?? const <Task>[]).where((task) {
      if (!task.isCompleted) return false;
      final at = task.completedAt?.toLocal();
      return at != null &&
          at.year == now.year &&
          at.month == now.month &&
          at.day == now.day;
    }).length;
    final pendingValue = tasks.hasValue ? '${buckets.pendingCount}' : '–';
    final completedValue = tasks.hasValue ? '$completedToday' : '–';
    final spacesValue = spaces.hasValue ? '${spaces.requireValue.length}' : '–';

    return Row(
      children: [
        Expanded(
          child: AppStatTile(
            backgroundColor: tileColor,
            key: pendingKey,
            icon: AppIcons.inbox_outlined,
            tint: colors.primary,
            value: pendingValue,
            label: '待完成',
            semanticLabel: '待完成 $pendingValue',
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: AppStatTile(
            backgroundColor: tileColor,
            key: completedTodayKey,
            icon: AppIcons.check_circle_outline,
            tint: colors.success,
            value: completedValue,
            label: '今日完成',
            semanticLabel: '今日完成 $completedValue',
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: AppStatTile(
            backgroundColor: tileColor,
            key: spacesKey,
            icon: AppIcons.groups_outlined,
            tint: AppColors.warning,
            value: spacesValue,
            label: '空间',
            semanticLabel: '空间 $spacesValue',
          ),
        ),
      ],
    );
  }
}
