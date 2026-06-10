import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SpaceMemberManagementPage extends ConsumerWidget {
  const SpaceMemberManagementPage({
    super.key,
    required this.space,
  });

  final Space space;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final members = ref.watch(spaceMembersProvider(space.id)).value ?? const [];
    final requests =
        ref.watch(spaceJoinRequestsProvider(space.id)).value ?? const [];
    final permission = ref.watch(spacePermissionProvider(space.id)).value ??
        const SpacePermission.member();

    return AppPageScaffold(
      safeArea: false,
      extendBodyBehindAppBar: true,
      appBar: AppGlassAppBar(title: l10n.spacesManageMembers),
      leading: AppIconButton(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: l10n.navBack,
        semanticLabel: l10n.navBack,
        variant: AppActionVariant.tertiary,
        size: AppActionSize.md,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppPageLayoutTokens.appBarHeaderActionContentInset(context),
          AppSpacing.pageHorizontal,
          AppSpacing.pageBottom,
        ),
        children: [
          if (permission.canManageMembers) ...[
            _SectionTitle(label: l10n.spacesJoinRequests),
            const SizedBox(height: AppSpacing.sm),
            if (requests.isEmpty)
              AppEmptyState(
                icon: AppIcons.groups_outlined,
                message: l10n.spacesNoJoinRequests,
                variant: AppEmptyStateVariant.quiet,
              )
            else
              for (final request in requests)
                _MemberRow(
                  member: request,
                  roleLabel: _roleLabel(context, request.role),
                  statusLabel: l10n.spacesStatusPending,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppButton(
                        label: l10n.spacesReject,
                        size: AppActionSize.sm,
                        variant: AppActionVariant.danger,
                        expand: false,
                        onPressed: () =>
                            ref.read(spacesProvider.notifier).rejectMember(
                                  spaceId: space.id,
                                  userId: request.userId,
                                ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppButton(
                        label: l10n.spacesApprove,
                        size: AppActionSize.sm,
                        expand: false,
                        onPressed: () =>
                            ref.read(spacesProvider.notifier).approveMember(
                                  spaceId: space.id,
                                  userId: request.userId,
                                ),
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: AppSpacing.sectionGap),
          ],
          _SectionTitle(label: l10n.spacesMembersList),
          const SizedBox(height: AppSpacing.sm),
          if (members.isEmpty)
            AppEmptyState(
              icon: AppIcons.groups_outlined,
              message: l10n.spacesNoMembers,
              variant: AppEmptyStateVariant.quiet,
            )
          else
            for (final member in members)
              _MemberRow(
                member: member,
                roleLabel: _roleLabel(context, member.role),
                trailing: _canManageMember(permission, member)
                    ? AppIconButton(
                        icon: AppIcons.settings_outlined,
                        tooltip: l10n.spacesMemberActions,
                        semanticLabel: l10n.spacesMemberActions,
                        variant: AppActionVariant.tertiary,
                        size: AppActionSize.sm,
                        shape: AppIconButtonShape.roundedRect,
                        onPressed: () => _showMemberActions(
                          context: context,
                          ref: ref,
                          permission: permission,
                          member: member,
                        ),
                      )
                    : null,
              ),
        ],
      ),
    );
  }

  bool _canManageMember(SpacePermission permission, SpaceMember member) {
    if (member.userId == _currentUserId()) return false;
    if (member.role == SpaceMemberRole.owner) return false;
    if (permission.canTransferOwnership) return true;
    return permission.canManageMembers && member.role == SpaceMemberRole.member;
  }

  Future<void> _showMemberActions({
    required BuildContext context,
    required WidgetRef ref,
    required SpacePermission permission,
    required SpaceMember member,
  }) async {
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (permission.canAssignAdmin &&
                    member.role == SpaceMemberRole.member)
                  AppButton(
                    label: l10n.spacesMakeAdmin,
                    leading: Icon(AppIcons.shield_outlined),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      ref.read(spacesProvider.notifier).setMemberRole(
                            spaceId: space.id,
                            userId: member.userId,
                            role: SpaceMemberRole.admin,
                          );
                    },
                  ),
                if (permission.canAssignAdmin &&
                    member.role == SpaceMemberRole.admin) ...[
                  AppButton(
                    label: l10n.spacesRevokeAdmin,
                    leading: Icon(AppIcons.person_outline),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      ref.read(spacesProvider.notifier).setMemberRole(
                            spaceId: space.id,
                            userId: member.userId,
                            role: SpaceMemberRole.member,
                          );
                    },
                  ),
                ],
                if (permission.canTransferOwnership) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: l10n.spacesTransferOwner,
                    leading: Icon(AppIcons.groups_rounded),
                    variant: AppActionVariant.secondary,
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      await _confirmTransfer(context, ref, member);
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: l10n.spacesRemoveMember,
                  leading: Icon(AppIcons.delete_outline),
                  variant: AppActionVariant.danger,
                  onPressed: () async {
                    Navigator.of(sheetContext).pop();
                    await _confirmRemove(context, ref, member);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmTransfer(
    BuildContext context,
    WidgetRef ref,
    SpaceMember member,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: l10n.spacesTransferOwnerTitle,
      message: l10n.spacesTransferOwnerConfirm(_memberName(member)),
      confirmLabel: l10n.commonConfirm,
    );
    if (!confirmed) return;
    await ref.read(spacesProvider.notifier).transferOwnership(
          spaceId: space.id,
          userId: member.userId,
        );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    WidgetRef ref,
    SpaceMember member,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: l10n.spacesRemoveMemberTitle,
      message: l10n.spacesRemoveMemberConfirm(_memberName(member)),
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(spacesProvider.notifier).removeMember(
          spaceId: space.id,
          userId: member.userId,
        );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTypography.sectionTitle.copyWith(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkTextPrimary
            : AppColors.textPrimary,
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.roleLabel,
    this.statusLabel,
    this.trailing,
  });

  final SpaceMember member;
  final String roleLabel;
  final String? statusLabel;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final name = _memberName(member);
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          CircleAvatar(
            radius: AppIconTokens.iconSizeMd,
            backgroundColor: AppColors.sharedBg,
            child: Text(
              name.substring(0, 1).toUpperCase(),
              style: AppTypography.captionBold.copyWith(
                color: AppColors.sharedFg,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    AppMetaBadge(label: roleLabel),
                    if (statusLabel != null)
                      AppMetaBadge(
                        label: statusLabel!,
                        variant: AppMetaBadgeVariant.muted,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            trailing!,
          ],
        ],
      ),
    );
  }
}

String _memberName(SpaceMember member) {
  final displayName = member.displayName?.trim();
  if (displayName != null && displayName.isNotEmpty) return displayName;
  return member.userId;
}

String _roleLabel(BuildContext context, SpaceMemberRole role) {
  final l10n = context.l10n;
  return switch (role) {
    SpaceMemberRole.owner => l10n.spacesRoleOwner,
    SpaceMemberRole.admin => l10n.spacesRoleAdmin,
    SpaceMemberRole.member => l10n.spacesRoleMember,
  };
}

String _currentUserId() {
  try {
    return Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
  } catch (_) {
    return 'local_user';
  }
}
