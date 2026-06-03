// ignore_for_file: unused_element

import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/shared_pool_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';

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
    return AppPageScaffold(
      safeArea: false,
      extendBodyBehindAppBar: true,
      appBar: AppGlassAppBar(
        title: l10n.spacesSharedPool,
      ),
      topOverlayAlignment: Alignment.topLeft,
      topOverlayPadding: AppPageLayoutTokens.appBarTopOverlayPadding(context),
      topOverlay: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: '返回',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      body: _tasks.isEmpty
          ? Padding(
              padding: EdgeInsets.only(
                top: AppPageLayoutTokens.appBarHeaderActionContentInset(
                  context,
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                  child: AppEmptyState(
                    icon: AppIcons.inbox_outlined,
                    message: l10n.spacesSharedPoolEmpty,
                    variant: AppEmptyStateVariant.quiet,
                  ),
                ),
              ),
            )
          : ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppPageLayoutTokens.appBarHeaderActionContentInset(context),
                AppSpacing.pageHorizontal,
                AppSpacing.pageHorizontal,
              ),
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
    );
  }
}
