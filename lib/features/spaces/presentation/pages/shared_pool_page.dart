// ignore_for_file: unused_element

import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/shared_pool_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';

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
    return AppLargeTitlePageScaffold(
      title: l10n.spacesSharedPool,
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: '返回',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      slivers: [
        if (_tasks.isEmpty)
          SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                  child: AppEmptyState(
                    icon: AppIcons.inbox_outlined,
                    message: l10n.spacesSharedPoolEmpty,
                    variant: AppEmptyStateVariant.quiet,
                  ),
                ),
              ))
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.sm,
              AppSpacing.pageHorizontal,
              AppSpacing.pageHorizontal,
            ),
            sliver: SliverList.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return SharedPoolTaskCard(
                  task: task,
                  isDark: isDark,
                  onIgnore: () => _ignoreTask(task),
                  onAdd: () => _pullTask(task),
                );
              },
            ),
          ),
      ],
    );
  }
}
