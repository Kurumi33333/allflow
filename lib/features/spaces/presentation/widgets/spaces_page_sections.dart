import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_join_card.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_shared_task_card.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_space_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'spaces_page_actions.dart';

class SpacesPageSections extends StatelessWidget {
  const SpacesPageSections({
    super.key,
    required this.isDark,
    required this.spacesAsync,
    required this.tasksAsync,
    required this.onJoinSpaceByCode,
    required this.onOpenSpace,
    required this.onViewAllSharedPool,
    required this.onIgnoreTask,
    required this.onAddTask,
  });

  final bool isDark;
  final AsyncValue<List<Space>> spacesAsync;
  final AsyncValue<List<SharedTask>> tasksAsync;
  final VoidCallback onJoinSpaceByCode;
  final void Function(Space space) onOpenSpace;
  final VoidCallback onViewAllSharedPool;
  final void Function(SharedTask task) onIgnoreTask;
  final Future<void> Function(SharedTask task) onAddTask;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final newCount = tasksAsync.value?.length ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: l10n.spacesYourSpaces,
          trailing: AppButton(
            label: l10n.spacesJoinCode,
            expand: false,
            variant: AppActionVariant.secondary,
            size: AppActionSize.sm,
            onPressed: onJoinSpaceByCode,
          ),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        ..._buildSpacesBody(context),
        const SizedBox(height: AppSpacing.sectionGap),
        AppSectionHeader(
          title: l10n.spacesSharedPool,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (newCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkPrimaryLight
                        : AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(
                    '$newCount ${l10n.spacesNewBadge}',
                    style: AppTypography.captionBold.copyWith(
                      color: isDark ? AppColors.darkPrimary : AppColors.primary,
                    ),
                  ),
                ),
              const SizedBox(width: AppSpacing.sm),
              TextButton(
                onPressed: onViewAllSharedPool,
                child: Text(l10n.spacesViewAll),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        ..._buildSharedTaskBody(context),
      ],
    );
  }

  List<Widget> _buildSpacesBody(BuildContext context) {
    final l10n = context.l10n;
    return spacesAsync.when(
      data: (spaces) {
        if (spaces.isEmpty) {
          return [
            SpacesJoinCard(
              isDark: isDark,
              title: '加入新空间',
              subtitle: '输入邀请码加入班级或小组',
              onTap: onJoinSpaceByCode,
            ),
            const SizedBox(height: AppSpacing.md),
            AppEmptyState(
              icon: AppIcons.groups_outlined,
              message: l10n.spacesEmpty,
              actionLabel: l10n.spacesJoinCode,
              onAction: onJoinSpaceByCode,
            ),
          ];
        }

        return [
          SpacesJoinCard(
            isDark: isDark,
            title: '加入新空间',
            subtitle: '输入邀请码加入班级或小组',
            onTap: onJoinSpaceByCode,
          ),
          const SizedBox(height: AppSpacing.md),
          ...spaces.map(
            (space) => SpacesSpaceCard(
              space: space,
              isDark: isDark,
              subtitle:
                  '${l10n.spacesMembers(space.memberCount)} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
              onTap: () => onOpenSpace(space),
            ),
          ),
        ];
      },
      loading: () => [
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.xl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
      error: (_, __) => [
        AppEmptyState(
          icon: AppIcons.error_outline,
          message: l10n.authUnknownError,
          actionLabel: l10n.commonSave,
          onAction: onJoinSpaceByCode,
        ),
      ],
    );
  }

  List<Widget> _buildSharedTaskBody(BuildContext context) {
    final l10n = context.l10n;
    return tasksAsync.when(
      data: (tasks) {
        if (tasks.isEmpty) {
          return [
            AppEmptyState(
              icon: AppIcons.inbox_outlined,
              message: l10n.spacesEmpty,
            ),
          ];
        }

        return tasks
            .map(
              (task) => SpacesSharedTaskCard(
                task: task,
                isDark: isDark,
                postedByLabel: postedByLabel(context, task.postedBy),
                postedByInitial: postedByInitial(task.postedBy),
                onIgnore: () => onIgnoreTask(task),
                onAdd: () => onAddTask(task),
              ),
            )
            .toList();
      },
      loading: () => [
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.xl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
      error: (_, __) => [
        AppEmptyState(
          icon: AppIcons.error_outline,
          message: l10n.authUnknownError,
          actionLabel: l10n.commonSave,
          onAction: onViewAllSharedPool,
        ),
      ],
    );
  }
}
