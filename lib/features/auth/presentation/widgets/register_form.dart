import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_feedback_banner.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_field_group.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_text_action.dart';
import 'package:flutter/material.dart';

class RegisterForm extends StatelessWidget {
  const RegisterForm({
    super.key,
    required this.formKey,
    required this.theme,
    required this.l10n,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.isLoading,
    required this.errorText,
    required this.isSuccess,
    required this.onRegister,
    required this.onGoLogin,
  });

  final GlobalKey<FormState> formKey;
  final ThemeData theme;
  final AppLocalizations l10n;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isLoading;
  final String? errorText;
  final bool isSuccess;
  final VoidCallback onRegister;
  final VoidCallback onGoLogin;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          Text(
            l10n.registerTitle,
            textAlign: TextAlign.center,
            style: AppTypography.displaySmall.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.registerSubtitle,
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
                controller: nameController,
                label: l10n.registerNameLabel,
                hint: l10n.registerNameHint,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.registerNameRequired;
                  }
                  return null;
                },
              ),
              AuthTextField(
                controller: emailController,
                label: l10n.registerEmailLabel,
                hint: l10n.registerEmailHint,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.registerEmailRequired;
                  }
                  if (!value.contains('@')) {
                    return l10n.registerEmailInvalid;
                  }
                  return null;
                },
              ),
              AuthTextField(
                controller: passwordController,
                label: l10n.registerPasswordLabel,
                hint: l10n.registerPasswordHint,
                isPassword: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.registerPasswordRequired;
                  }
                  if (value.length < 6) {
                    return l10n.registerPasswordTooShort;
                  }
                  return null;
                },
              ),
            ],
          ),
          if (errorText != null) ...[
            const SizedBox(height: AppSpacing.md),
            AuthFeedbackBanner(
              message: errorText!,
              isSuccess: isSuccess,
            ),
          ],
          const SizedBox(height: AppSpacing.pageHorizontal),
          SizedBox(
            child: AppButton(
              onPressed: isLoading ? null : onRegister,
              label: l10n.registerSubmit,
              loading: isLoading,
              size: AppActionSize.lg,
              radius: AppRadius.authAction,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: AppTextAction(
              onPressed: onGoLogin,
              label: l10n.registerHasAccount,
            ),
          ),
        ],
      ),
    );
  }
}
