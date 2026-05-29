import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SpacesSpaceCard extends StatelessWidget {
  const SpacesSpaceCard({
    super.key,
    required this.space,
    required this.isDark,
    required this.onTap,
    required this.subtitle,
  });

  final Space space;
  final bool isDark;
  final VoidCallback onTap;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final accent = space.type == 'class'
        ? (isDark ? AppColors.darkPrimary : AppColors.primary)
        : (isDark ? AppColors.darkSuccess : AppColors.success);

    return AppTaskCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      onTap: onTap,
      title: space.name,
      subtitle: subtitle,
      leading: AppIconBadge(
        icon: space.type == 'class'
            ? AppIcons.school_outlined
            : AppIcons.groups_outlined,
        backgroundColor: accent,
        iconColor: Colors.white,
        shape: AppIconBadgeShape.circle,
        opticalOffsetX: space.type == 'class'
            ? AppIconTokens.opticalOffsetNone
            : AppIconTokens.peopleBadgeOpticalOffsetX,
      ),
      trailing: Icon(
        AppIcons.chevron_right,
        color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
        size: 20,
      ),
    );
  }
}
