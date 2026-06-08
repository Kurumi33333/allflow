import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final String? Function(String?)? validator;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscurePassword = true;

  @override
  void didUpdateWidget(covariant AuthTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isPassword && oldWidget.isPassword) {
      _obscurePassword = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final obscureText = widget.isPassword && _obscurePassword;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTypography.labelBold.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.sm2),
        TextFormField(
          controller: widget.controller,
          obscureText: obscureText,
          validator: widget.validator,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppTypography.label.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            prefixIcon: Icon(
              widget.icon,
              color: theme.colorScheme.onSurfaceVariant,
              size: AppIconTokens.iconSizeSm,
            ),
            suffixIcon: widget.isPassword
                ? SizedBox(
                    width: AppActionTokens.iconBtnSizeMd,
                    child: Tooltip(
                      message: obscureText ? '显示密码' : '隐藏密码',
                      child: AppPressableSurface(
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        padding: const EdgeInsets.all(AppSpacing.md3),
                        semanticLabel: obscureText ? '显示密码' : '隐藏密码',
                        child: Icon(
                          obscureText
                              ? AppIcons.visibility
                              : AppIcons.visibility_off,
                          color: theme.colorScheme.onSurfaceVariant,
                          size: AppIconTokens.iconSizeSm,
                        ),
                      ),
                    ),
                  )
                : null,
            suffixIconConstraints: widget.isPassword
                ? const BoxConstraints.tightFor(
                    width: AppActionTokens.iconBtnSizeMd,
                    height: AppActionTokens.iconBtnSizeMd,
                  )
                : null,
            border: AppShapes.smoothInputBorder(
              AppRadius.input,
              side: BorderSide(color: theme.colorScheme.outline),
            ),
            enabledBorder: AppShapes.smoothInputBorder(
              AppRadius.input,
              side: BorderSide(color: theme.colorScheme.outline),
            ),
            focusedBorder: AppShapes.smoothInputBorder(
              AppRadius.input,
              side: BorderSide(color: theme.colorScheme.primary),
            ),
            errorBorder: AppShapes.smoothInputBorder(
              AppRadius.input,
              side: BorderSide(color: theme.colorScheme.error),
            ),
            focusedErrorBorder: AppShapes.smoothInputBorder(
              AppRadius.input,
              side: BorderSide(color: theme.colorScheme.error),
            ),
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.35),
          ),
          style: TextStyle(color: theme.colorScheme.onSurface),
        ),
      ],
    );
  }
}
