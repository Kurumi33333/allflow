import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_space_card.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SpacesPageSections extends StatelessWidget {
  const SpacesPageSections({
    super.key,
    required this.isDark,
    required this.spacesAsync,
    required this.onOpenSpace,
    this.pendingSharedTaskSpaceIds = const <String>{},
  });

  final bool isDark;
  final AsyncValue<List<Space>> spacesAsync;
  final void Function(Space space) onOpenSpace;
  final Set<String> pendingSharedTaskSpaceIds;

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
              onTap: () => onOpenSpace(spaces[index]),
            ),
            if (index != spaces.length - 1)
              Padding(
                padding: const EdgeInsets.only(
                  left: AppIconTokens.badgeSizeLg + AppSpacing.lg,
                ),
                child: Divider(
                  height: 1,
                  color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                ),
              ),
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

class SpacesPageSpacesList extends StatelessWidget {
  const SpacesPageSpacesList({
    super.key,
    required this.isDark,
    required this.spaces,
    required this.pendingApplications,
    required this.padding,
    required this.onOpenSpace,
    this.pendingSharedTaskSpaceIds = const <String>{},
  });

  final bool isDark;
  final List<Space> spaces;
  final List<Space> pendingApplications;
  final EdgeInsetsGeometry padding;
  final void Function(Space space) onOpenSpace;
  final Set<String> pendingSharedTaskSpaceIds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView.separated(
      padding: padding,
      itemCount: spaces.length + pendingApplications.length,
      itemBuilder: (context, index) {
        final isPending = index >= spaces.length;
        final space = isPending
            ? pendingApplications[index - spaces.length]
            : spaces[index];
        return SpacesSpaceCard(
          space: space,
          isDark: isDark,
          subtitle: isPending
              ? '${l10n.spacesStatusPending} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}'
              : '${l10n.spacesMembers(space.memberCount)} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
          hasPendingSharedTasks:
              !isPending && pendingSharedTaskSpaceIds.contains(space.id),
          onTap: isPending ? null : () => onOpenSpace(space),
        );
      },
      separatorBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(
            left: AppIconTokens.badgeSizeLg + AppSpacing.lg,
          ),
          child: Divider(
            height: 1,
            color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
          ),
        );
      },
    );
  }
}
