import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:gap/gap.dart';

class InboxSharedTaskCard extends StatelessWidget {
  const InboxSharedTaskCard({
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
                      ?.copyWith(fontWeight: FontWeight.w400),
                ),
              ),
              Text(
                dueLabel,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (task.isImportant) ...[
                const Gap(AppSpacing.xs2),
                AppMetaBadge.important(),
              ],
            ],
          ),
          const Gap(AppSpacing.md3),
          Row(
            children: [
              AppButton(
                onPressed: onIgnore,
                label: '忽略',
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
                expand: false,
              ),
              const Gap(AppSpacing.sm),
              AppButton(
                onPressed: onAdd,
                label: '加入我的待办',
                size: AppActionSize.sm,
                expand: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
