import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/providers/app_metadata_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SettingsEditProfileSection extends ConsumerWidget {
  const SettingsEditProfileSection({
    super.key,
    required this.isDark,
    required this.l10n,
    required this.isSaving,
    required this.displayName,
    required this.profileFormKey,
    required this.displayNameController,
    required this.emailController,
    required this.onResetProfile,
    required this.onSaveProfile,
    required this.onManageAccountData,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final bool isSaving;
  final String displayName;
  final GlobalKey<FormState> profileFormKey;
  final TextEditingController displayNameController;
  final TextEditingController emailController;
  final Future<void> Function() onResetProfile;
  final Future<void> Function() onSaveProfile;
  final VoidCallback onManageAccountData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metadata = ref.watch(appMetadataProvider);
    return SettingsSectionCard(
      isDark: isDark,
      children: [
        SettingsActionRow(
          isDark: isDark,
          icon: AppIcons.person_outline,
          badgeColor: SettingsIconBadge.gray,
          title: l10n.settingsProfileDetails,
          trailingValue: displayName,
          onTap: () => _openProfileDetail(context),
          trailing: SettingsChevron(isDark: isDark),
        ),
        Divider(
          height: 1,
          indent: AppActionTokens.settingsDividerIndent,
          color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
        ),
        SettingsActionRow(
          isDark: isDark,
          icon: AppIcons.info_outline,
          badgeColor: SettingsIconBadge.gray,
          title: '应用版本',
          trailingValue: metadata.maybeWhen(
            data: (info) => '${info.version}+${info.buildNumber}',
            orElse: () => '读取中',
          ),
          trailing: const SizedBox.shrink(),
        ),
        Divider(
          height: 1,
          indent: AppActionTokens.settingsDividerIndent,
          color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
        ),
        SettingsActionRow(
          isDark: isDark,
          icon: AppIcons.shield_outlined,
          badgeColor: SettingsIconBadge.indigo,
          title: l10n.settingsAccountData,
          onTap: onManageAccountData,
          trailing: SettingsChevron(isDark: isDark),
        ),
      ],
    );
  }

  void _openProfileDetail(BuildContext context) {
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (_) => SettingsDetailPage(
          title: l10n.settingsProfileDetails,
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            borderRadius: AppRadius.pageOptionCard,
            showShadow: false,
            child: _ProfileForm(
              l10n: l10n,
              isSaving: isSaving,
              profileFormKey: profileFormKey,
              displayNameController: displayNameController,
              emailController: emailController,
              onResetProfile: onResetProfile,
              onSaveProfile: onSaveProfile,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileForm extends StatelessWidget {
  const _ProfileForm({
    required this.l10n,
    required this.isSaving,
    required this.profileFormKey,
    required this.displayNameController,
    required this.emailController,
    required this.onResetProfile,
    required this.onSaveProfile,
  });

  final AppLocalizations l10n;
  final bool isSaving;
  final GlobalKey<FormState> profileFormKey;
  final TextEditingController displayNameController;
  final TextEditingController emailController;
  final Future<void> Function() onResetProfile;
  final Future<void> Function() onSaveProfile;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Form(
      key: profileFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsAccountDetails,
            style: AppTypography.captionBold.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _StyledTextField(
            controller: displayNameController,
            label: l10n.registerNameLabel,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l10n.registerNameRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          _StyledTextField(
            controller: emailController,
            label: l10n.registerEmailLabel,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) {
                return l10n.registerEmailRequired;
              }
              if (!text.contains('@')) {
                return l10n.registerEmailInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  onPressed: isSaving ? null : () => onResetProfile(),
                  label: l10n.commonCancel,
                  variant: AppActionVariant.tertiary,
                  size: AppActionSize.md,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  onPressed: isSaving ? null : () => onSaveProfile(),
                  label: l10n.commonSave,
                  size: AppActionSize.md,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StyledTextField extends StatelessWidget {
  const _StyledTextField({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      decoration: ShapeDecoration(
        color: colors.surfaceRaised,
        shape: AppShapes.smoothRect(
          AppRadius.input,
          side: BorderSide(
            color: colors.border,
          ),
        ),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: AppTypography.bodyLarge.copyWith(
          color: colors.textPrimary,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: AppTypography.captionBold.copyWith(
            color: colors.textTertiary,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md2,
          ),
        ),
      ),
    );
  }
}
