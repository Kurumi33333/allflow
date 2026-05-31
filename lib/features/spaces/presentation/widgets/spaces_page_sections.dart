import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_shared_task_card.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_space_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'spaces_page_actions.dart';

class SpacesPageSections extends StatelessWidget {
  const SpacesPageSections({
    super.key,
    required this.isDark,
    required this.spacesAsync,
    required this.tasksAsync,
    required this.onCreateSpace,
    required this.onJoinSpaceByCode,
    required this.onOpenSpace,
    required this.onViewAllSharedPool,
    required this.onIgnoreTask,
    required this.onAddTask,
  });

  final bool isDark;
  final AsyncValue<List<Space>> spacesAsync;
  final AsyncValue<List<SharedTask>> tasksAsync;
  final VoidCallback onCreateSpace;
  final VoidCallback onJoinSpaceByCode;
  final void Function(Space space) onOpenSpace;
  final VoidCallback onViewAllSharedPool;
  final void Function(SharedTask task) onIgnoreTask;
  final Future<void> Function(SharedTask task) onAddTask;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spaces = spacesAsync.valueOrNull ?? const <Space>[];
    final sharedTasks = tasksAsync.valueOrNull ?? const <SharedTask>[];
    final hasSpaces = spaces.isNotEmpty;
    final hasSharedTasks = sharedTasks.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: l10n.spacesYourSpaces,
          trailing: hasSpaces
              ? AppButton(
                  label: l10n.spacesJoinSpace,
                  expand: false,
                  variant: AppActionVariant.secondary,
                  size: AppActionSize.sm,
                  onPressed: onJoinSpaceByCode,
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.blockGap),
        ..._buildSpacesBody(context),
        if (hasSpaces) ...[
          const SizedBox(height: AppSpacing.sectionGap),
          AppSectionHeader(
            title: l10n.spacesSharedPool,
            trailing: hasSharedTasks
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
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
                          '${sharedTasks.length} ${l10n.spacesNewBadge}',
                          style: AppTypography.captionBold.copyWith(
                            color: isDark
                                ? AppColors.darkPrimary
                                : AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppButton(
                        label: l10n.spacesViewAll,
                        expand: false,
                        variant: AppActionVariant.tertiary,
                        size: AppActionSize.sm,
                        onPressed: onViewAllSharedPool,
                      ),
                    ],
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.blockGap),
          ..._buildSharedTaskBody(context),
        ],
      ],
    );
  }

  List<Widget> _buildSpacesBody(BuildContext context) {
    final l10n = context.l10n;
    return spacesAsync.when(
      data: (spaces) {
        if (spaces.isEmpty) {
          return [
            _SpacesOnboardingCard(
              isDark: isDark,
              title: l10n.spacesEmptyTitle,
              subtitle: l10n.spacesEmptySubtitle,
              primaryLabel: l10n.spacesJoinSpace,
              secondaryLabel: l10n.spacesCreateSpace,
              onPrimaryTap: onJoinSpaceByCode,
              onSecondaryTap: onCreateSpace,
            ),
          ];
        }

        return spaces
            .map(
              (space) => SpacesSpaceCard(
                space: space,
                isDark: isDark,
                subtitle:
                    '${l10n.spacesMembers(space.memberCount)} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
                onTap: () => onOpenSpace(space),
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
        _SpacesHintCard(
          isDark: isDark,
          icon: AppIcons.error_outline,
          message: l10n.authUnknownError,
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
            _SpacesHintCard(
              isDark: isDark,
              icon: AppIcons.inbox_outlined,
              message: l10n.spacesSharedPoolEmpty,
              compact: true,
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
        _SpacesHintCard(
          isDark: isDark,
          icon: AppIcons.error_outline,
          message: l10n.authUnknownError,
        ),
      ],
    );
  }
}

class _SpacesOnboardingCard extends StatelessWidget {
  const _SpacesOnboardingCard({
    required this.isDark,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimaryTap,
    required this.onSecondaryTap,
  });

  final bool isDark;
  final String title;
  final String subtitle;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimaryTap;
  final VoidCallback onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      showShadow: false,
      backgroundColor:
          isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
      borderColor: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color:
                  isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
            child: Icon(
              AppIcons.groups_outlined,
              color: isDark ? AppColors.darkPrimary : AppColors.primary,
              size: AppIconTokens.lg,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: AppTypography.titleLarge.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: AppTypography.bodyMedium.copyWith(
              color:
                  isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: primaryLabel,
            size: AppActionSize.md,
            onPressed: onPrimaryTap,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: secondaryLabel,
            variant: AppActionVariant.tertiary,
            size: AppActionSize.md,
            onPressed: onSecondaryTap,
          ),
        ],
      ),
    );
  }
}

class _SpacesHintCard extends StatelessWidget {
  const _SpacesHintCard({
    required this.isDark,
    required this.icon,
    required this.message,
    this.compact = false,
  });

  final bool isDark;
  final IconData icon;
  final String message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      showShadow: false,
      backgroundColor:
          isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
      borderColor: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPaddingLarge,
        vertical: compact ? AppSpacing.md : AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width:
                compact ? AppIconTokens.badgeSizeSm : AppIconTokens.badgeSizeMd,
            height:
                compact ? AppIconTokens.badgeSizeSm : AppIconTokens.badgeSizeMd,
            decoration: BoxDecoration(
              color:
                  isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isDark ? AppColors.darkPrimary : AppColors.primary,
              size: AppIconTokens.iconSizeMd,
            ),
          ),
          SizedBox(height: compact ? AppSpacing.xs : AppSpacing.md),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
