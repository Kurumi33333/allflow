import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';

/// iOS Settings-style row: label on the left, borderless field on the right.
/// Place inside an `AuthFieldGroup`, which supplies the card and dividers.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.isPassword = false,
    this.validator,
  });

  static const double _labelWidth = 72;

  final TextEditingController controller;
  final String label;
  final String hint;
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
    final colors = AppColors.of(context);
    final obscureText = widget.isPassword && _obscurePassword;
    final noBorder = AppShapes.smoothInputBorder(AppRadius.input);
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AuthTextField._labelWidth,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(
                widget.label,
                style: AppTypography.labelBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: widget.controller,
              obscureText: obscureText,
              validator: widget.validator,
              style: AppTypography.label.copyWith(color: colors.textPrimary),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: AppTypography.label.copyWith(
                  color: colors.textTertiary,
                ),
                filled: false,
                border: noBorder,
                enabledBorder: noBorder,
                focusedBorder: noBorder,
                errorBorder: noBorder,
                focusedErrorBorder: noBorder,
                contentPadding: EdgeInsets.only(
                  top: AppSpacing.md,
                  bottom: AppSpacing.md,
                  right: widget.isPassword ? 0 : AppSpacing.md,
                ),
                suffixIcon: widget.isPassword
                    ? Tooltip(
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
                            color: colors.textTertiary,
                            size: AppIconTokens.iconSizeSm,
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}
