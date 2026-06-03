import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_space_card.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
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
    required this.onCreateSpace,
    required this.onJoinSpaceByCode,
    required this.onOpenSpace,
  });

  final bool isDark;
  final AsyncValue<List<Space>> spacesAsync;
  final VoidCallback onCreateSpace;
  final VoidCallback onJoinSpaceByCode;
  final void Function(Space space) onOpenSpace;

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
            _SpacesOnboardingCard(
              isDark: isDark,
              title: l10n.spacesEmptyTitle,
              subtitle: l10n.spacesEmptySubtitle,
              primaryLabel: l10n.spacesJoinSpace,
              secondaryLabel: l10n.spacesCreateSpace,
              onPrimaryTap: onJoinSpaceByCode,
              onSecondaryTap: onCreateSpace,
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
    required this.padding,
    required this.onOpenSpace,
  });

  final bool isDark;
  final List<Space> spaces;
  final EdgeInsetsGeometry padding;
  final void Function(Space space) onOpenSpace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView.separated(
      padding: padding,
      itemCount: spaces.length,
      itemBuilder: (context, index) {
        final space = spaces[index];
        return SpacesSpaceCard(
          space: space,
          isDark: isDark,
          subtitle:
              '${l10n.spacesMembers(space.memberCount)} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
          onTap: () => onOpenSpace(space),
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

class _SpacesOnboardingCard extends StatelessWidget {
  const _SpacesOnboardingCard({
    required this.isDark,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimaryTap,
    required this.onSecondaryTap,
  });

  final bool isDark;
  final String title;
  final String subtitle;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimaryTap;
  final VoidCallback onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      showShadow: false,
      backgroundColor:
          isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
      borderColor: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color:
                  isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
            child: Icon(
              AppIcons.groups_outlined,
              color: isDark ? AppColors.darkPrimary : AppColors.primary,
              size: AppIconTokens.lg,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: AppTypography.titleLarge.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: AppTypography.bodyMedium.copyWith(
              color:
                  isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: primaryLabel,
            size: AppActionSize.md,
            onPressed: onPrimaryTap,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: secondaryLabel,
            variant: AppActionVariant.tertiary,
            size: AppActionSize.md,
            onPressed: onSecondaryTap,
          ),
        ],
      ),
    );
  }
}
