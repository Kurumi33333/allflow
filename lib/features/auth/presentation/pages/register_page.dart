import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/features/auth/presentation/auth_error_mapper.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_page_shell.dart';
import 'package:allflow/features/auth/presentation/widgets/register_form.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum _FeedbackType { error, success }

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLoading = false;
  String? _errorText;
  _FeedbackType? _feedbackType;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorText = null;
      _feedbackType = null;
    });

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        data: {'display_name': _nameCtrl.text.trim()},
      );

      if (!mounted) return;

      if (response.session != null) {
        context.go(AppRoutes.home);
      } else {
        setState(() {
          _errorText = context.l10n.registerSuccessPendingConfirmation;
          _feedbackType = _FeedbackType.success;
        });
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorText = mapAuthError(error, context.l10n);
        _feedbackType = _FeedbackType.error;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorText = context.l10n.authUnknownError;
        _feedbackType = _FeedbackType.error;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AuthPageShell(
      child: RegisterForm(
        formKey: _formKey,
        theme: theme,
        l10n: l10n,
        nameController: _nameCtrl,
        emailController: _emailCtrl,
        passwordController: _passwordCtrl,
        isLoading: _isLoading,
        errorText: _errorText,
        isSuccess: _feedbackType == _FeedbackType.success,
        onRegister: _register,
        onGoLogin: () => context.go(AppRoutes.login),
      ),
    );
  }
}
