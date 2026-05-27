import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_detail_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';

class SpaceDetailPage extends ConsumerStatefulWidget {
  const SpaceDetailPage({super.key, required this.space});

  final Space space;

  @override
  ConsumerState<SpaceDetailPage> createState() =>
      _SpaceDetailPageState();
}

class _SpaceDetailPageState extends ConsumerState<SpaceDetailPage> {
  List<SharedTask> get _tasks {
    final all =
        ref.watch(sharedTasksProvider).value ?? const [];
    return all
        .where((task) => task.spaceId == widget.space.id)
        .toList();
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
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal),
          children: [
            const SizedBox(height: AppSpacing.pageTop),
            Row(
              children: [
                IconButton(
                  icon: Icon(AppIcons.arrow_back_ios_new,
                      size: 20,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary),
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
              padding:
                  const EdgeInsets.all(AppSpacing.cardPaddingLarge),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: accent,
                        borderRadius:
                            BorderRadius.circular(AppRadius.sm)),
                    child: Icon(
                        widget.space.type == 'class'
                            ? AppIcons.school_outlined
                            : AppIcons.groups_outlined,
                        color: Colors.white,
                        size: 22),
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
                message: l10n.spacesEmpty,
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






