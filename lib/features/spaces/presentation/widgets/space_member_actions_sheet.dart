import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_member_row.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showSpaceMemberActionsSheet({
  required BuildContext context,
  required WidgetRef ref,
  required String spaceId,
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
                          spaceId: spaceId,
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
                          spaceId: spaceId,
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
                    await _confirmTransfer(context, ref, spaceId, member);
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
                  await _confirmRemove(context, ref, spaceId, member);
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
  String spaceId,
  SpaceMember member,
) async {
  final l10n = context.l10n;
  final confirmed = await showAppConfirmDialog(
    context: context,
    title: l10n.spacesTransferOwnerTitle,
    message: l10n.spacesTransferOwnerConfirm(memberDisplayName(member)),
    confirmLabel: l10n.commonConfirm,
  );
  if (!confirmed) return;
  await ref.read(spacesProvider.notifier).transferOwnership(
        spaceId: spaceId,
        userId: member.userId,
      );
}

Future<void> _confirmRemove(
  BuildContext context,
  WidgetRef ref,
  String spaceId,
  SpaceMember member,
) async {
  final l10n = context.l10n;
  final confirmed = await showAppConfirmDialog(
    context: context,
    title: l10n.spacesRemoveMemberTitle,
    message: l10n.spacesRemoveMemberConfirm(memberDisplayName(member)),
    destructive: true,
  );
  if (!confirmed) return;
  await ref.read(spacesProvider.notifier).removeMember(
        spaceId: spaceId,
        userId: member.userId,
      );
}
