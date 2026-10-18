import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_group_card.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_member_actions_sheet.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_member_row.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/core/auth/current_user.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SpaceMemberManagementPage extends ConsumerWidget {
  const SpaceMemberManagementPage({
    super.key,
    required this.space,
  });

  final Space space;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final membersAsync = ref.watch(spaceMembersProvider(space.id));
    final requestsAsync = ref.watch(spaceJoinRequestsProvider(space.id));
    final permissionAsync = ref.watch(spacePermissionProvider(space.id));
    final members = membersAsync.valueOrNull ?? const <SpaceMember>[];
    final requests = requestsAsync.valueOrNull ?? const <SpaceMember>[];
    final permission = permissionAsync.valueOrNull;

    final slivers = permission == null
        ? <Widget>[
            _asyncStateSliver(
              hasError: permissionAsync.hasError,
              errorMessage: l10n.authUnknownError,
            ),
          ]
        : <Widget>[
            if (permission.canManageMembers) ...[
              SliverToBoxAdapter(
                child: SpaceSectionHeader(
                  label: l10n.spacesJoinRequests,
                  count: requestsAsync.hasValue ? requests.length : null,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
              if (!requestsAsync.hasValue)
                _asyncStateSliver(
                  hasError: requestsAsync.hasError,
                  errorMessage: l10n.authUnknownError,
                )
              else if (requests.isEmpty)
                SliverToBoxAdapter(
                  child: SpaceGroupCard(
                    children: [
                      AppEmptyState(
                        icon: AppIcons.groups_outlined,
                        message: l10n.spacesNoJoinRequests,
                        variant: AppEmptyStateVariant.inline,
                      ),
                    ],
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: SpaceGroupCard(
                    children: [
                      for (final request in requests)
                        SpaceMemberRow(
                          member: request,
                          roleLabel: memberRoleLabel(context, request.role),
                          statusLabel: l10n.spacesStatusPending,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppButton(
                                label: l10n.spacesReject,
                                size: AppActionSize.sm,
                                variant: AppActionVariant.danger,
                                expand: false,
                                onPressed: () => ref
                                    .read(spacesProvider.notifier)
                                    .rejectMember(
                                      spaceId: space.id,
                                      userId: request.userId,
                                    ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              AppButton(
                                label: l10n.spacesApprove,
                                size: AppActionSize.sm,
                                expand: false,
                                onPressed: () => ref
                                    .read(spacesProvider.notifier)
                                    .approveMember(
                                      spaceId: space.id,
                                      userId: request.userId,
                                    ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.sectionGap),
              ),
            ],
            SliverToBoxAdapter(
              child: SpaceSectionHeader(
                label: l10n.spacesMembersList,
                count: membersAsync.hasValue ? members.length : null,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
            if (!membersAsync.hasValue)
              _asyncStateSliver(
                hasError: membersAsync.hasError,
                errorMessage: l10n.authUnknownError,
              )
            else if (members.isEmpty)
              SliverToBoxAdapter(
                child: AppEmptyState(
                  icon: AppIcons.groups_outlined,
                  message: l10n.spacesNoMembers,
                  variant: AppEmptyStateVariant.quiet,
                ),
              )
            else
              // A class can have dozens of members: build rows lazily and let
              // DecoratedSliver paint the grouped card behind them.
              DecoratedSliver(
                decoration: ShapeDecoration(
                  color: AppColors.of(context).surfaceRaised,
                  shape: AppShapes.smoothRect(AppSpacing.lg),
                ),
                sliver: SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  sliver: SliverList.builder(
                    itemCount: members.length,
                    itemBuilder: (context, index) {
                      final member = members[index];
                      final row = SpaceMemberRow(
                        member: member,
                        roleLabel: memberRoleLabel(context, member.role),
                        trailing: _canManageMember(permission, member)
                            ? AppIconButton(
                                icon: AppIcons.settings_outlined,
                                tooltip: l10n.spacesMemberActions,
                                semanticLabel: l10n.spacesMemberActions,
                                variant: AppActionVariant.tertiary,
                                size: AppActionSize.sm,
                                shape: AppIconButtonShape.roundedRect,
                                onPressed: () => showSpaceMemberActionsSheet(
                                  context: context,
                                  ref: ref,
                                  spaceId: space.id,
                                  permission: permission,
                                  member: member,
                                ),
                              )
                            : null,
                      );
                      if (index == members.length - 1) return row;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          row,
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.of(context).borderSubtle,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
          ];

    return AppLargeTitlePageScaffold(
      title: l10n.spacesManageMembers,
      leading: AppIconButton(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: l10n.navBack,
        semanticLabel: l10n.navBack,
        variant: AppActionVariant.tertiary,
        size: AppActionSize.md,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.sm,
            AppSpacing.pageHorizontal,
            AppSpacing.pageBottom,
          ),
          sliver: SliverMainAxisGroup(slivers: slivers),
        ),
      ],
    );
  }

  bool _canManageMember(SpacePermission permission, SpaceMember member) {
    if (member.userId == currentUserIdOrLocal()) return false;
    if (member.role == SpaceMemberRole.owner) return false;
    if (permission.canTransferOwnership) return true;
    return permission.canManageMembers && member.role == SpaceMemberRole.member;
  }
}

Widget _asyncStateSliver({
  required bool hasError,
  required String errorMessage,
}) {
  if (hasError) {
    return SliverToBoxAdapter(
      child: AppEmptyState(
        icon: AppIcons.error_outline,
        message: errorMessage,
        variant: AppEmptyStateVariant.quiet,
      ),
    );
  }

  return const SliverToBoxAdapter(
    child: SizedBox(
      height: AppSpacing.sectionGap * 2,
      child: Center(
        child: CupertinoActivityIndicator(),
      ),
    ),
  );
}
