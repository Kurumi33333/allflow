import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/features/capture/presentation/services/capture_input_sanitizer.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_round_icon_action.dart';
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
    this.voiceEnabled = true,
    this.voiceUnavailableMessage = '语音输入不可用',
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
  final bool voiceEnabled;
  final String voiceUnavailableMessage;
  final FocusNode? focusNode;

  @override
  State<CaptureQuickAddSection> createState() => _CaptureQuickAddSectionState();
}

class _CaptureQuickAddSectionState extends State<CaptureQuickAddSection> {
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

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final backgroundColor =
        isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;
    final inputText = widget.controller.text.trim();
    final useExpandedInput = inputText.contains('\n') ||
        inputText.length > CaptureTokens.quickAddExpandedInputThreshold;
    final textField = _CaptureQuickAddTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      hintText: widget.hintText,
      isDark: isDark,
      onInputChanged: widget.onInputChanged,
    );
    final voiceButton = CaptureRoundIconAction(
      key: const Key('captureQuickAddVoiceButton'),
      tooltip: widget.voiceEnabled ? '语音输入' : widget.voiceUnavailableMessage,
      icon: AppIcons.mic_none_outlined,
      onPressed: widget.voiceEnabled ? widget.onVoiceTap : null,
    );
    final submitButton = CaptureRoundIconAction(
      key: const Key('captureQuickAddSubmitButton'),
      tooltip: '提交任务',
      icon: AppIcons.arrow_upward,
      onPressed: _canSubmit ? widget.onSubmit : null,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(
            minHeight: CaptureTokens.quickAddHeight,
            maxHeight: CaptureTokens.quickAddMaxHeight,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md3),
          decoration: ShapeDecoration(
            color: backgroundColor,
            shape: AppShapes.smoothRect(
              CaptureTokens.quickAddRadius,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: useExpandedInput ? null : CaptureTokens.quickAddHeight,
                child: Row(
                  crossAxisAlignment: useExpandedInput
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: useExpandedInput ? AppSpacing.xs2 : 0,
                      ),
                      child: _CaptureQuickAddLeadingIcon(isDark: isDark),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: useExpandedInput
                              ? CaptureTokens.quickAddExpandedTextMaxHeight
                              : CaptureTokens.quickAddCompactTextMaxHeight,
                        ),
                        child: textField,
                      ),
                    ),
                    if (!useExpandedInput) ...[
                      const SizedBox(width: AppSpacing.sm),
                      voiceButton,
                      const SizedBox(
                        width: CaptureTokens.quickAddActionGapCompact,
                      ),
                      submitButton,
                    ],
                  ],
                ),
              ),
              if (useExpandedInput) ...[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    voiceButton,
                    const SizedBox(
                      width: CaptureTokens.quickAddActionGapCompact,
                    ),
                    submitButton,
                  ],
                ),
              ],
            ],
          ),
        ),
        if (widget.recognitionHint.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs2),
          Text(
            widget.recognitionHint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: widget.hasRecognizedDueAt
                  ? AppColors.primary
                  : (isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.textTertiary),
            ),
          ),
        ],
      ],
    );
  }
}

class _CaptureQuickAddLeadingIcon extends StatelessWidget {
  const _CaptureQuickAddLeadingIcon({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Icon(
      AppIcons.bolt_outlined,
      color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
      size: AppIconTokens.smPlus,
    );
  }
}

class _CaptureQuickAddTextField extends StatelessWidget {
  const _CaptureQuickAddTextField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.isDark,
    required this.onInputChanged,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hintText;
  final bool isDark;
  final ValueChanged<String> onInputChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('captureQuickAddTextField'),
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      onChanged: onInputChanged,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textAlignVertical: TextAlignVertical.center,
      minLines: 1,
      maxLines: null,
      maxLength: CaptureTokens.quickAddMaxInputLength,
      inputFormatters: [
        captureInputSanitizingFormatter(),
        LengthLimitingTextInputFormatter(
          CaptureTokens.quickAddMaxInputLength,
        ),
      ],
      decoration: InputDecoration(
        hintText: hintText,
        counterText: '',
        hintStyle: AppTypography.bodyLarge.copyWith(
          color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        contentPadding: EdgeInsets.zero,
        isDense: true,
      ),
      style: AppTypography.bodyLarge.copyWith(
        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
      ),
    );
  }
}
