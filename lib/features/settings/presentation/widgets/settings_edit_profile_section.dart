import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';

class SettingsEditProfileSection extends StatelessWidget {
  const SettingsEditProfileSection({
    super.key,
    required this.isDark,
    required this.l10n,
    required this.isSaving,
    required this.profileExpanded,
    required this.displayName,
    required this.profileFormKey,
    required this.displayNameController,
    required this.emailController,
    required this.onToggleProfile,
    required this.onResetProfile,
    required this.onSaveProfile,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final bool isSaving;
  final bool profileExpanded;
  final String displayName;
  final GlobalKey<FormState> profileFormKey;
  final TextEditingController displayNameController;
  final TextEditingController emailController;
  final VoidCallback onToggleProfile;
  final Future<void> Function() onResetProfile;
  final Future<void> Function() onSaveProfile;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.xl,
      showShadow: false,
      backgroundColor: isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
      child: Column(
        children: [
          SettingsActionRow(
            isDark: isDark,
            icon: Icons.person_outline,
            title: l10n.settingsEditProfile,
            subtitle: displayName,
            onTap: onToggleProfile,
            trailing: AnimatedRotation(
              turns: profileExpanded ? 0.5 : 0,
              duration: AppMotion.fast,
              child: Icon(
                Icons.keyboard_arrow_down,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
                size: 20,
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.cardPadding,
                0,
                AppSpacing.cardPadding,
                AppSpacing.md,
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceSecondary
                      : AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                  ),
                ),
                child: Form(
                  key: profileFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '账号资料',
                        style: AppTypography.captionBold.copyWith(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _StyledTextField(
                        isDark: isDark,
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
                        isDark: isDark,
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
                            child: OutlinedButton(
                              onPressed: isSaving ? null : () => onResetProfile(),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.button),
                                ),
                              ),
                              child: Text(l10n.commonCancel),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isSaving ? null : () => onSaveProfile(),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                backgroundColor: isDark
                                    ? AppColors.darkPrimary
                                    : AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.button),
                                ),
                              ),
                              child: Text(l10n.commonSave),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '保存后会同步到当前账号资料与本地缓存',
                        style: AppTypography.caption.copyWith(
                          color: isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            crossFadeState: profileExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: AppMotion.fast,
          ),
        ],
      ),
    );
  }
}

class _StyledTextField extends StatelessWidget {
  const _StyledTextField({
    required this.isDark,
    required this.controller,
    required this.label,
    this.keyboardType,
    this.validator,
  });

  final bool isDark;
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceRaised : AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.input),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: AppTypography.bodyLarge.copyWith(
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: AppTypography.captionBold.copyWith(
            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}
