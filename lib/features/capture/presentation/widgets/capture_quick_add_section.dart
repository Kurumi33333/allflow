import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_round_icon_action.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'capture_tokens.dart';

class CaptureQuickAddSection extends StatefulWidget {
  const CaptureQuickAddSection({
    super.key,
    required this.isDark,
    required this.hintText,
    required this.submitText,
    required this.emptyMessage,
    required this.controller,
    required this.onInputChanged,
    required this.recognitionHint,
    required this.hasRecognizedDueAt,
    required this.onVoiceTap,
    required this.onSubmit,
    this.focusNode,
  });

  final bool isDark;
  final String hintText;
  final String submitText;
  final String emptyMessage;
  final TextEditingController controller;
  final ValueChanged<String> onInputChanged;
  final String recognitionHint;
  final bool hasRecognizedDueAt;
  final VoidCallback onVoiceTap;
  final VoidCallback onSubmit;
  final FocusNode? focusNode;

  @override
  State<CaptureQuickAddSection> createState() => _CaptureQuickAddSectionState();
}

class _CaptureQuickAddSectionState extends State<CaptureQuickAddSection> {
  bool _hasFocus = false;

  bool get _canSubmit => widget.controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant CaptureQuickAddSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      widget.controller.addListener(_handleControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    super.dispose();
  }

  void _handleControllerChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _handleFocusChanged(bool value) {
    if (_hasFocus == value) return;
    setState(() => _hasFocus = value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final backgroundColor = isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;
    final baseShadowColor = isDark
        ? Colors.black.withValues(alpha: 0.38)
        : AppColors.textPrimary.withValues(alpha: 0.1);
    final focusShadowColor = isDark
        ? Colors.black.withValues(alpha: 0.46)
        : Colors.black.withValues(alpha: 0.16);

    return Container(
      height: CaptureTokens.quickAddHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: [
          BoxShadow(
            color: _hasFocus ? focusShadowColor : baseShadowColor,
            blurRadius: _hasFocus ? 22 : 16,
            spreadRadius: _hasFocus ? 1 : 0,
            offset: const Offset(0, CaptureTokens.quickActionShadowOffsetY),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.bolt_outlined,
            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
            size: AppIconTokens.smPlus,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Focus(
              onFocusChange: _handleFocusChanged,
              child: TextField(
                key: const Key('captureQuickAddTextField'),
                controller: widget.controller,
                focusNode: widget.focusNode,
                autofocus: true,
                onChanged: widget.onInputChanged,
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: AppTypography.bodyLarge.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
                style: AppTypography.bodyLarge.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppRoundIconAction(
            key: const Key('captureQuickAddVoiceButton'),
            tooltip: '语音输入',
            icon: AppIcons.mic_none_outlined,
            variant: AppActionVariant.secondary,
            onPressed: widget.onVoiceTap,
          ),
          const SizedBox(width: CaptureTokens.quickAddActionGapCompact),
          AppRoundIconAction(
            key: const Key('captureQuickAddSubmitButton'),
            tooltip: '提交任务',
            icon: AppIcons.arrow_upward,
            variant: AppActionVariant.secondary,
            onPressed: _canSubmit ? widget.onSubmit : null,
          ),
        ],
      ),
    );
  }
}
