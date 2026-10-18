import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/features/auth/presentation/auth_error_mapper.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_page_shell.dart';
import 'package:allflow/features/auth/presentation/widgets/login_form.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLoading = false;
  String? _errorText;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      context.go(AppRoutes.home);
    } catch (error) {
      AppLog.info(
        'auth',
        'sign-in failed: ${authErrorDebugCategory(error)}',
      );
      if (!mounted) return;
      setState(() => _errorText = mapAuthError(error, context.l10n));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendPasswordReset() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorText = context.l10n.loginEmailInvalid);
      return;
    }
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      if (!mounted) return;
      showAppFeedbackSnackBar(context, context.l10n.loginPasswordResetSent);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorText = mapAuthError(error, context.l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AuthPageShell(
      child: LoginForm(
        formKey: _formKey,
        theme: theme,
        l10n: l10n,
        emailController: _emailCtrl,
        passwordController: _passwordCtrl,
        isLoading: _isLoading,
        errorText: _errorText,
        onSignIn: _signIn,
        onResetPassword: _sendPasswordReset,
        onGoRegister: () => context.go(AppRoutes.register),
      ),
    );
  }
}
