import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/spaces/presentation/pages/space_detail_page.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_actions.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_sections.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _SpacesPageMenuAction { join, create }

class SpacesPage extends ConsumerStatefulWidget {
  const SpacesPage({super.key});

  @override
  ConsumerState<SpacesPage> createState() => _SpacesPageState();
}

class _SpacesPageState extends ConsumerState<SpacesPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacesAsync = ref.watch(spacesProvider);
    final spaces = spacesAsync.valueOrNull ?? const [];
    final hasSpaces = spaces.isNotEmpty;
    final topInset = AppPageLayoutTokens.topOverlayInset(context);
    final bottomInset = AppPageLayoutTokens.bottomInset(context);
    final contentPadding = EdgeInsets.fromLTRB(
      AppSpacing.pageHorizontal,
      hasSpaces
          ? AppPageLayoutTokens.headerActionContentInset(context)
          : topInset,
      AppSpacing.pageHorizontal,
      bottomInset,
    );
    void openSpace(Space space) {
      Navigator.of(context).push(
        appSecondaryPageRoute(
          builder: (_) => SpaceDetailPage(space: space),
        ),
      );
    }

    return AppPageScaffold(
      safeArea: false,
      padding: contentPadding,
      body: hasSpaces
          ? SpacesPageSpacesList(
              isDark: Theme.of(context).brightness == Brightness.dark,
              spaces: spaces,
              padding: contentPadding,
              onOpenSpace: openSpace,
            )
          : null,
      actions: hasSpaces
          ? [
              AppHeaderRoundMenuAction<_SpacesPageMenuAction>(
                icon: AppIcons.plus,
                tooltip: '${l10n.spacesJoinSpace} / ${l10n.spacesCreateSpace}',
                items: [
                  AppHeaderRoundMenuActionItem(
                    value: _SpacesPageMenuAction.join,
                    label: l10n.spacesJoinSpace,
                    icon: AppIcons.groups_outlined,
                  ),
                  AppHeaderRoundMenuActionItem(
                    value: _SpacesPageMenuAction.create,
                    label: l10n.spacesCreateSpace,
                    icon: AppIcons.add_rounded,
                  ),
                ],
                onSelected: (value) {
                  switch (value) {
                    case _SpacesPageMenuAction.join:
                      joinSpaceByCode(context: context, ref: ref);
                    case _SpacesPageMenuAction.create:
                      createSpace(context: context, ref: ref);
                  }
                },
              ),
            ]
          : null,
      children: hasSpaces
          ? null
          : [
              SpacesPageSections(
                isDark: Theme.of(context).brightness == Brightness.dark,
                spacesAsync: spacesAsync,
                onCreateSpace: () => createSpace(context: context, ref: ref),
                onJoinSpaceByCode: () =>
                    joinSpaceByCode(context: context, ref: ref),
                onOpenSpace: openSpace,
              ),
            ],
    );
  }
}
