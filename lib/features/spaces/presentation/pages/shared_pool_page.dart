// ignore_for_file: unused_element

import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/shared_pool_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';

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
                          icon: AppIcons.inbox_outlined,
                          message: l10n.spacesEmpty,
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(
                          AppSpacing.pageHorizontal),
                      children: _tasks
                          .map(
                            (task) => SharedPoolTaskCard(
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





