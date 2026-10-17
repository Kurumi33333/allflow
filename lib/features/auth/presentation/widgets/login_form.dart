import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_feedback_banner.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_field_group.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/actions/app_text_action.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
  final VoidCallback onGoRegister;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.xxl),
            Text(
              l10n.appTitle,
              textAlign: TextAlign.center,
              style: AppTypography.displayLarge.copyWith(
                color: theme.colorScheme.onSurface,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.loginTagline,
              textAlign: TextAlign.center,
              style: AppTypography.titleMedium.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: AppSpacing.xl2),
            AuthFieldGroup(
              children: [
                AuthTextField(
                  controller: emailController,
                  label: l10n.loginEmailLabel,
                  hint: l10n.loginEmailHint,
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
                AuthTextField(
                  controller: passwordController,
                  label: l10n.loginPasswordLabel,
                  hint: l10n.loginPasswordHint,
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.loginPasswordRequired;
                    }
                    return null;
                  },
                ),
              ],
            ),
            if (errorText != null) ...[
              const SizedBox(height: AppSpacing.md),
              AuthFeedbackBanner(message: errorText!),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: AppTextAction(
                onPressed: isLoading ? null : onResetPassword,
                label: l10n.loginForgotPassword,
                alignment: Alignment.centerRight,
              ),
            ),
            const SizedBox(height: AppSpacing.pageHorizontal),
            SizedBox(
              child: AppButton(
                onPressed: isLoading ? null : onSignIn,
                label: l10n.loginSubmit,
                loading: isLoading,
                radius: AppRadius.authAction,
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
                  backgroundColor: AppColors.of(context).surfaceRaised,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md3),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  AppIcons.info_outline,
                  size: AppIconTokens.xs,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs2),
                AppPressableSurface(
                  onPressed: () => context.push(AppRoutes.privacy),
                  semanticLabel: l10n.loginPrivacyNotice,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Text(
                    l10n.loginPrivacyNotice,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.of(context).textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
