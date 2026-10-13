import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_spaces_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_member_avatar.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:flutter/material.dart';

class SpaceMemberSectionTitle extends StatelessWidget {
  const SpaceMemberSectionTitle({super.key, required this.label});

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

class SpaceMemberRow extends StatelessWidget {
  const SpaceMemberRow({
    super.key,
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
    final name = memberDisplayName(member);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          SpaceMemberAvatar(
            member: member,
            size: AppIconTokens.iconSizeMd * 2,
            borderWidth: AppSpacesTokens.memberAvatarBorderWidth,
            surfaceColor: isDark ? AppColors.darkSurfaceRaised : AppColors.card,
            initialColor: AppColors.sharedFg,
            fallbackBackgroundColor: AppColors.sharedBg,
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

String memberDisplayName(SpaceMember member) {
  final displayName = member.displayName?.trim();
  if (displayName != null && displayName.isNotEmpty) return displayName;
  return '未命名用户';
}

String memberRoleLabel(BuildContext context, SpaceMemberRole role) {
  final l10n = context.l10n;
  return switch (role) {
    SpaceMemberRole.owner => l10n.spacesRoleOwner,
    SpaceMemberRole.admin => l10n.spacesRoleAdmin,
    SpaceMemberRole.member => l10n.spacesRoleMember,
  };
}
