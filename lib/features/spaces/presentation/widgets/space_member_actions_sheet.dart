import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_member_row.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_group_card.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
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
  await showAppBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      final colors = AppColors.of(sheetContext);
      final canMakeAdmin =
          permission.canAssignAdmin && member.role == SpaceMemberRole.member;
      final canRevokeAdmin =
          permission.canAssignAdmin && member.role == SpaceMemberRole.admin;
      return AppBottomSheetScaffold(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (canMakeAdmin ||
                canRevokeAdmin ||
                permission.canTransferOwnership) ...[
              SpaceGroupCard(
                padding: EdgeInsets.zero,
                color: colors.surface,
                children: [
                  if (canMakeAdmin)
                    _SheetActionRow(
                      icon: AppIcons.shield_outlined,
                      color: colors.primary,
                      label: l10n.spacesMakeAdmin,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        ref.read(spacesProvider.notifier).setMemberRole(
                              spaceId: spaceId,
                              userId: member.userId,
                              role: SpaceMemberRole.admin,
                            );
                      },
                    ),
                  if (canRevokeAdmin)
                    _SheetActionRow(
                      icon: AppIcons.person_outline,
                      color: SettingsIconBadge.gray,
                      label: l10n.spacesRevokeAdmin,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        ref.read(spacesProvider.notifier).setMemberRole(
                              spaceId: spaceId,
                              userId: member.userId,
                              role: SpaceMemberRole.member,
                            );
                      },
                    ),
                  if (permission.canTransferOwnership)
                    _SheetActionRow(
                      icon: AppIcons.groups_rounded,
                      color: AppColors.warning,
                      label: l10n.spacesTransferOwner,
                      onTap: () async {
                        Navigator.of(sheetContext).pop();
                        await _confirmTransfer(context, ref, spaceId, member);
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            SpaceGroupCard(
              padding: EdgeInsets.zero,
              color: colors.surface,
              children: [
                _SheetActionRow(
                  icon: AppIcons.delete_outline,
                  color: colors.error,
                  label: l10n.spacesRemoveMember,
                  danger: true,
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _confirmRemove(context, ref, spaceId, member);
                  },
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _SheetActionRow extends StatelessWidget {
  const _SheetActionRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return AppActionRow(
      leading: SettingsIconBadge(icon: icon, color: color),
      title: label,
      danger: danger,
      trailing: danger
          ? const SizedBox.shrink()
          : Icon(
              AppIcons.chevron_right,
              size: AppSpacing.md,
              color: AppColors.of(context).textTertiary,
            ),
      onTap: onTap,
    );
  }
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
