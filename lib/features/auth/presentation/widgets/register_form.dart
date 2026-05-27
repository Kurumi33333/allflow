import 'package:allflow/features/auth/presentation/widgets/auth_feedback_banner.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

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
        children: [
          const SizedBox(height: 48),
          Text(
            l10n.registerTitle,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.registerSubtitle,
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 40),
          AuthTextField(
            controller: nameController,
            label: l10n.registerNameLabel,
            hint: l10n.registerNameHint,
            icon: AppIcons.person_outline,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l10n.registerNameRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          AuthTextField(
            controller: emailController,
            label: l10n.registerEmailLabel,
            hint: l10n.registerEmailHint,
            icon: AppIcons.email_outlined,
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
          const SizedBox(height: 20),
          AuthTextField(
            controller: passwordController,
            label: l10n.registerPasswordLabel,
            hint: l10n.registerPasswordHint,
            icon: AppIcons.lock_outline,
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
          if (errorText != null) ...[
            const SizedBox(height: 16),
            AuthFeedbackBanner(
              message: errorText!,
              isSuccess: isSuccess,
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: isLoading ? null : onRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                elevation: 0,
              ),
              child: isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          theme.colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : Text(
                      l10n.registerSubmit,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: onGoLogin,
            child: Text(
              l10n.registerHasAccount,
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

