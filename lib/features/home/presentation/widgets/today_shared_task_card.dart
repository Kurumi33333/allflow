import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class TodaySharedTaskCard extends StatelessWidget {
  const TodaySharedTaskCard({
    super.key,
    required this.task,
    required this.onAdd,
    required this.onIgnore,
  });

  final SharedTask task;
  final VoidCallback onAdd;
  final VoidCallback onIgnore;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dueLabel = formatSharedDue(task.dueAt);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceOverlay.withValues(alpha: 0.64),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border:
            Border.all(color: AppColors.surfaceOverlay.withValues(alpha: 0.90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            task.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium,
          ),
          const Gap(AppSpacing.sm - 2),
          Row(
            children: [
              Icon(Icons.groups_rounded, size: 16, color: colorScheme.tertiary),
              const Gap(AppSpacing.sm - 2),
              Expanded(
                child: Text(
                  task.spaceName.isEmpty ? '共享池' : task.spaceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                dueLabel,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Gap(AppSpacing.sm + 2),
          Row(
            children: [
              TextButton(
                onPressed: onIgnore,
                child: const Text('忽略'),
              ),
              const Gap(AppSpacing.sm),
              FilledButton(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  shape: const StadiumBorder(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                child: const Text('加入我的待办'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
