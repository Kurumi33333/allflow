import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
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
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md3),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md3,
      ),
      backgroundColor: colorScheme.surface,
      borderColor: colorScheme.outlineVariant,
      showShadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            task.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium,
          ),
          const Gap(AppSpacing.xs),
          Row(
            children: [
              Icon(
                AppIcons.groups_rounded,
                size: AppSpacing.md,
                color: colorScheme.tertiary,
              ),
              const Gap(AppSpacing.xs),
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
          const Gap(AppSpacing.md3),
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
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

