import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_pool_page.dart';
import 'package:allflow/features/spaces/presentation/pages/space_detail_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_actions.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_sections.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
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

    return AppPageScaffold(
      title: l10n.spacesTitle,
      children: [
        AppPageHeader(
          leading: Navigator.of(context).canPop()
              ? IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                )
              : null,
          title: l10n.spacesTitle,
          subtitle: l10n.spacesSubtitle,
          trailing: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkPrimary : AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.white, size: 20),
              onPressed: () => createSpace(context: context, ref: ref),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        SpacesPageSections(
          isDark: isDark,
          spacesAsync: spacesAsync,
          tasksAsync: tasksAsync,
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
}
