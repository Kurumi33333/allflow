import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/data/remote/supabase_space_client.dart';
import 'package:allflow/features/auth/presentation/auth_error_mapper.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_page_shell.dart';
import 'package:allflow/features/auth/presentation/widgets/login_form.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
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
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _errorText = mapAuthError(error, context.l10n));
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorText = context.l10n.authUnknownError);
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.loginPasswordResetSent)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorText = context.l10n.authUnknownError);
    }
  }

  Future<void> _joinByInviteCode() async {
    final codeCtrl = TextEditingController();
    bool? submitted;
    try {
      submitted = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final l10n = dialogContext.l10n;
          return AlertDialog(
            title: Text(l10n.loginJoinClass),
            content: TextField(
              controller: codeCtrl,
              decoration: InputDecoration(labelText: l10n.loginInviteCodeLabel),
            ),
            actions: [
              AppButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                label: l10n.commonCancel,
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
                expand: false,
              ),
              AppButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                label: l10n.commonSave,
                variant: AppActionVariant.secondary,
                size: AppActionSize.sm,
                expand: false,
              ),
            ],
          );
        },
      );
    } finally {
      codeCtrl.dispose();
    }
    if (submitted != true) return;
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.loginJoinNeedLogin)),
      );
      return;
    }
    final inviteCode = codeCtrl.text.trim();
    if (inviteCode.isEmpty) return;
    final client = SupabaseSpaceClient(Supabase.instance.client);
    final spaceId = await client.resolveInviteCode(inviteCode);
    if (spaceId == null) {
      if (!mounted) return;
      setState(() => _errorText = context.l10n.loginInviteCodeInvalid);
      return;
    }
    await client.joinSpace(spaceId, currentUser.id, 'member');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.loginJoinSuccess)),
    );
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
        onJoinByInviteCode: _joinByInviteCode,
        onGoRegister: () => context.go(AppRoutes.register),
      ),
    );
  }
}
