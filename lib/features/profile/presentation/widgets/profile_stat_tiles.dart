import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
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
    final tasks = ref.watch(todayTasksProvider);
    final buckets = ref.watch(inboxBucketsProvider);
    final spaces = ref.watch(spacesProvider);

    final now = DateTime.now();
    final completedToday = buckets.completed.where((task) {
      final at = task.completedAt?.toLocal();
      return at != null &&
          at.year == now.year &&
          at.month == now.month &&
          at.day == now.day;
    }).length;

    return Row(
      children: [
        Expanded(
          child: _StatTile(
            key: pendingKey,
            icon: AppIcons.inbox_outlined,
            tint: colors.primary,
            value: tasks.hasValue ? '${buckets.pendingCount}' : '–',
            label: '待完成',
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: _StatTile(
            key: completedTodayKey,
            icon: AppIcons.check_circle_outline,
            tint: colors.success,
            value: tasks.hasValue ? '$completedToday' : '–',
            label: '今日完成',
          ),
        ),
        const SizedBox(width: AppSpacing.sm2),
        Expanded(
          child: _StatTile(
            key: spacesKey,
            icon: AppIcons.groups_outlined,
            tint: AppColors.warning,
            value: spaces.hasValue ? '${spaces.requireValue.length}' : '–',
            label: '空间',
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    super.key,
    required this.icon,
    required this.tint,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color tint;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressableSurface(
      semanticLabel: '$label $value',
      backgroundColor: colors.surfaceRaised,
      customBorder: AppShapes.smoothRect(InboxPageTokens.summaryTileRadius),
      padding: const EdgeInsets.all(InboxPageTokens.summaryTilePadding),
      alignment: Alignment.topLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: InboxPageTokens.summaryIconCircle,
                height: InboxPageTokens.summaryIconCircle,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: Icon(icon, size: AppSpacing.md, color: Colors.white),
              ),
              const Spacer(),
              Text(
                value,
                style: AppTypography.headlineMedium.copyWith(
                  fontSize: InboxPageTokens.summaryCountSize,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs2),
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
