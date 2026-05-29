import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_detail_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';

class SpaceDetailPage extends ConsumerStatefulWidget {
  const SpaceDetailPage({super.key, required this.space});

  final Space space;

  @override
  ConsumerState<SpaceDetailPage> createState() => _SpaceDetailPageState();
}

class _SpaceDetailPageState extends ConsumerState<SpaceDetailPage> {
  List<SharedTask> get _tasks {
    final all = ref.watch(sharedTasksProvider).value ?? const [];
    return all.where((task) => task.spaceId == widget.space.id).toList();
  }

  void _ignoreTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).ignoreTask(task.id);
  }

  void _pullTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).pullTask(task);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final accent = widget.space.type == 'class'
        ? (isDark ? AppColors.darkPrimary : AppColors.primary)
        : (isDark ? AppColors.darkSuccess : AppColors.success);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding:
              const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
          children: [
            const SizedBox(height: AppSpacing.pageTop),
            Row(
              children: [
                AppIconButton(
                  icon: AppIcons.arrow_back_ios_new,
                  tooltip: '返回',
                  variant: AppActionVariant.tertiary,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    widget.space.name,
                    style: AppTypography.navTitle.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
              child: Row(
                children: [
                  AppIconBadge(
                    icon: widget.space.type == 'class'
                        ? AppIcons.school_outlined
                        : AppIcons.groups_outlined,
                    backgroundColor: accent,
                    iconColor: Colors.white,
                    shape: AppIconBadgeShape.circle,
                    size: AppIconTokens.badgeSizeMd,
                    iconSize: AppIconTokens.iconSizeMd,
                    opticalOffsetX: widget.space.type == 'class'
                        ? AppIconTokens.opticalOffsetNone
                        : AppIconTokens.peopleBadgeOpticalOffsetX,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.space.name,
                            style: AppTypography.titleLarge.copyWith(
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.textPrimary,
                            )),
                        const SizedBox(height: 4),
                        Text(
                            '${l10n.spacesMembers(widget.space.memberCount)} · ${widget.space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
                            style: AppTypography.meta.copyWith(
                              color: isDark
                                  ? AppColors.darkTextTertiary
                                  : AppColors.textTertiary,
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            Text(l10n.spacesDetailSharedTasks,
                style: AppTypography.sectionTitle.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                )),
            const SizedBox(height: AppSpacing.blockGap),
            if (_tasks.isEmpty)
              AppEmptyState(
                icon: AppIcons.inbox_outlined,
                message: l10n.spacesSharedPoolEmpty,
              )
            else
              ..._tasks.map(
                (task) => SpaceDetailTaskCard(
                  task: task,
                  isDark: isDark,
                  onIgnore: () => _ignoreTask(task),
                  onAdd: () => _pullTask(task),
                ),
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
