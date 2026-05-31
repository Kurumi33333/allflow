import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_pool_page.dart';
import 'package:allflow/features/spaces/presentation/pages/space_detail_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_actions.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_sections.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SpacesPage extends ConsumerStatefulWidget {
  const SpacesPage({super.key});

  @override
  ConsumerState<SpacesPage> createState() => _SpacesPageState();
}

class _SpacesPageState extends ConsumerState<SpacesPage> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final spacesAsync = ref.watch(spacesProvider);
    final tasksAsync = ref.watch(sharedTasksProvider);
    final spaces = spacesAsync.valueOrNull ?? const [];
    final sharedTasks = tasksAsync.valueOrNull ?? const [];
    final topInset =
        MediaQuery.paddingOf(context).top + kToolbarHeight - AppSpacing.md - 30;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 136;

    return AppPageScaffold(
      title: l10n.spacesTitle,
      safeArea: false,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        topInset,
        AppSpacing.pageHorizontal,
        bottomInset,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _spacesSummary(
                  l10n: l10n,
                  spacesCount: spaces.length,
                  sharedTaskCount: sharedTasks.length,
                ),
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.textTertiary,
                ),
              ),
            ),
            AppIconButton(
              icon: AppIcons.plus,
              tooltip: l10n.spacesCreateSpace,
              size: AppActionSize.md,
              onPressed: () => createSpace(context: context, ref: ref),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        SpacesPageSections(
          isDark: isDark,
          spacesAsync: spacesAsync,
          tasksAsync: tasksAsync,
          onCreateSpace: () => createSpace(context: context, ref: ref),
          onJoinSpaceByCode: () => joinSpaceByCode(context: context, ref: ref),
          onOpenSpace: (space) => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => SpaceDetailPage(space: space),
            ),
          ),
          onViewAllSharedPool: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SharedPoolPage()),
          ),
          onIgnoreTask: (task) => ignoreSharedTask(ref, task),
          onAddTask: (task) => pullSharedTask(ref, task),
        ),
      ],
    );
  }

  String _spacesSummary({
    required AppLocalizations l10n,
    required int spacesCount,
    required int sharedTaskCount,
  }) {
    if (sharedTaskCount == 0) {
      return l10n.spacesSummaryNoSharedTasks(spacesCount);
    }
    return l10n.spacesSummaryWithSharedTasks(spacesCount, sharedTaskCount);
  }
}
