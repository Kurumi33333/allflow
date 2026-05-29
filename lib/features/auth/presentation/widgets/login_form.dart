import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_feedback_banner.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({
    super.key,
    required this.formKey,
    required this.theme,
    required this.l10n,
    required this.emailController,
    required this.passwordController,
    required this.isLoading,
    required this.errorText,
    required this.onSignIn,
    required this.onResetPassword,
    required this.onJoinByInviteCode,
    required this.onGoRegister,
  });

  final GlobalKey<FormState> formKey;
  final ThemeData theme;
  final AppLocalizations l10n;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isLoading;
  final String? errorText;
  final VoidCallback onSignIn;
  final VoidCallback onResetPassword;
  final VoidCallback onJoinByInviteCode;
  final VoidCallback onGoRegister;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'CampusTodo',
            style: AppTypography.displayLarge.copyWith(
              color: theme.colorScheme.onSurface,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.loginTagline,
            style: AppTypography.titleMedium.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: AppSpacing.xl2),
          AuthTextField(
            controller: emailController,
            label: l10n.loginEmailLabel,
            hint: l10n.loginEmailHint,
            icon: AppIcons.email_outlined,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l10n.loginEmailRequired;
              }
              if (!value.contains('@')) {
                return l10n.loginEmailInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.pageHorizontal),
          AuthTextField(
            controller: passwordController,
            label: l10n.loginPasswordLabel,
            hint: l10n.loginPasswordHint,
            icon: AppIcons.lock_outline,
            isPassword: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n.loginPasswordRequired;
              }
              if (value.length < 6) {
                return l10n.loginPasswordTooShort;
              }
              return null;
            },
          ),
          if (errorText != null) ...[
            const SizedBox(height: AppSpacing.md),
            AuthFeedbackBanner(message: errorText!),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: AppButton(
              onPressed: isLoading ? null : onResetPassword,
              label: l10n.loginForgotPassword,
              variant: AppActionVariant.tertiary,
              size: AppActionSize.sm,
              expand: false,
            ),
          ),
          const SizedBox(height: AppSpacing.pageHorizontal),
          SizedBox(
            child: AppButton(
              onPressed: isLoading ? null : onSignIn,
              label: l10n.loginSubmit,
              loading: isLoading,
            ),
          ),
          const SizedBox(height: AppSpacing.lg2),
          Row(
            children: [
              Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  l10n.loginDivider,
                  style: AppTypography.captionBold.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg2),
          SizedBox(
            child: AppButton(
              onPressed: isLoading ? null : onJoinByInviteCode,
              label: l10n.loginJoinClass,
              variant: AppActionVariant.tertiary,
              size: AppActionSize.lg,
            ),
          ),
          const SizedBox(height: AppSpacing.xl2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${l10n.loginNoAccount} ',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
              AppButton(
                onPressed: onGoRegister,
                label: l10n.loginCreateAccount,
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
                expand: false,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                AppIcons.info_outline,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs2),
              Text(
                l10n.loginPrivacyNotice,
                style: AppTypography.micro.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
