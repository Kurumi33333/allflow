import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_spaces_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_space_card.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SpacesPageSections extends StatelessWidget {
  const SpacesPageSections({
    super.key,
    required this.isDark,
    required this.spacesAsync,
    required this.onOpenSpace,
    required this.onJoinSpace,
    this.pendingSharedTaskSpaceIds = const <String>{},
    this.activeTaskCounts = const <String, int>{},
    this.completedTaskCounts = const <String, int>{},
  });

  final bool isDark;
  final AsyncValue<List<Space>> spacesAsync;
  final void Function(Space space) onOpenSpace;
  final VoidCallback onJoinSpace;
  final Set<String> pendingSharedTaskSpaceIds;
  final Map<String, int> activeTaskCounts;
  final Map<String, int> completedTaskCounts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _buildSpacesBody(context),
    );
  }

  List<Widget> _buildSpacesBody(BuildContext context) {
    final l10n = context.l10n;
    return spacesAsync.when(
      data: (spaces) {
        if (spaces.isEmpty) {
          return [
            AppEmptyState(
              icon: AppIcons.groups_outlined,
              message: l10n.spacesEmptyTitle,
              supportingText: l10n.spacesEmptySubtitle,
              actionLabel: l10n.spacesJoinSpace,
              onAction: onJoinSpace,
              variant: AppEmptyStateVariant.quiet,
            ),
          ];
        }

        return [
          for (var index = 0; index < spaces.length; index++) ...[
            SpacesSpaceCard(
              space: spaces[index],
              isDark: isDark,
              subtitle:
                  '${l10n.spacesMembers(spaces[index].memberCount)} · ${spaces[index].type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
              hasPendingSharedTasks:
                  pendingSharedTaskSpaceIds.contains(spaces[index].id),
              activeTaskCount: activeTaskCounts[spaces[index].id] ?? 0,
              completedTaskCount: completedTaskCounts[spaces[index].id] ?? 0,
              onTap: () => onOpenSpace(spaces[index]),
            ),
            if (index != spaces.length - 1)
              const SizedBox(height: AppSpacesTokens.cardVerticalGap),
          ],
        ];
      },
      loading: () => [
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.xl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
      error: (_, __) => [
        AppEmptyState(
          icon: AppIcons.error_outline,
          message: l10n.authUnknownError,
        ),
      ],
    );
  }
}
