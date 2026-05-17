import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_primary_button.dart';

class SharedPoolPage extends ConsumerStatefulWidget {
  const SharedPoolPage({super.key});

  @override
  ConsumerState<SharedPoolPage> createState() => _SharedPoolPageState();
}

class _SharedPoolPageState extends ConsumerState<SharedPoolPage> {
  List<SharedTask> get _tasks =>
      ref.watch(sharedTasksProvider).value ?? const [];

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
    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.sm),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new,
                        size: 20,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.spacesSharedPool,
                      style: AppTypography.navTitle.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _tasks.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(
                            AppSpacing.pageHorizontal),
                        child: AppEmptyState(
                          icon: Icons.inbox_outlined,
                          message: l10n.spacesEmpty,
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(
                          AppSpacing.pageHorizontal),
                      children: _tasks
                          .map(
                            (task) => _SharedTaskCard(
                              task: task,
                              isDark: isDark,
                              onIgnore: () => _ignoreTask(task),
                              onAdd: () => _pullTask(task),
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SharedTaskCard extends StatelessWidget {
  const _SharedTaskCard({
    required this.task,
    required this.isDark,
    required this.onIgnore,
    required this.onAdd,
  });

  final SharedTask task;
  final bool isDark;
  final VoidCallback onIgnore;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(task.title,
                    style: AppTypography.sectionTitle.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    )),
              ),
              if (task.isImportant)
                Icon(Icons.star,
                    color: isDark
                        ? AppColors.darkWarning
                        : AppColors.warning,
                    size: 20),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined,
                  size: 14,
                  color: isDark
                      ? AppColors.darkError
                      : AppColors.error),
              const SizedBox(width: 6),
              Text(formatSharedDue(task.dueAt),
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkError
                        : AppColors.error,
                    fontWeight: FontWeight.w500,
                  )),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: isDark
                    ? AppColors.darkSurfaceMuted
                    : AppColors.surfaceMuted,
                child: Text(
                    task.postedBy.isNotEmpty
                        ? task.postedBy.substring(0, 1)
                        : '?',
                    style: AppTypography.captionBold.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    )),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.spacesPostedBy(task.postedBy),
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  )),
              const Spacer(),
              TextButton(
                onPressed: onIgnore,
                child: Text(l10n.spacesIgnore),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppPrimaryButton(
                label: l10n.spacesAddToMyTodo,
                expand: false,
                onPressed: onAdd,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
